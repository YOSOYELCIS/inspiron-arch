#!/usr/bin/env bash

set -euo pipefail

source "$REPO_DIR/scripts/common.sh"

SYSTEM_DIR="$REPO_DIR/system"
BACKUP_DIR="/var/backups/inspiron-arch/$(date +%Y%m%d-%H%M%S)-$$"

info "Starting boot configuration validation."

require_command findmnt
require_command bootctl

# Verify UEFI firmware.
if [[ ! -d /sys/firmware/efi ]]; then
    warn "UEFI unavailable. Automatic boot configuration skipped."
    exit 0
fi

# Verify that the EFI partition is mounted.
if ! findmnt --mountpoint /boot >/dev/null 2>&1; then
    warn "No separate /boot filesystem detected."
    exit 0
fi

# Verify the expected bootloader.
if ! sudo bootctl --esp-path=/boot is-installed; then
    warn "systemd-boot could not be confirmed."
    warn "Automatic boot configuration skipped."
    exit 0
fi

info "systemd-boot installation confirmed."

BOOT_FS="$(findmnt -nro FSTYPE --mountpoint /boot)"
ROOT_FS="$(findmnt -nro FSTYPE --mountpoint /)"
ROOT_UUID="$(findmnt -nro UUID --mountpoint /)"

# Restrict automatic configuration to our supported layout.
if [[ "$BOOT_FS" != "vfat" ]] ||
   [[ "$ROOT_FS" != "ext4" ]] ||
   [[ -z "$ROOT_UUID" ]]; then

    warn "Unsupported filesystem layout."
    warn "Existing boot configuration will be preserved."
    exit 0
fi

info "Compatible filesystem layout detected."
info "Root UUID: $ROOT_UUID"

ENTRY_DIR="/boot/loader/entries"

if [[ ! -d "$ENTRY_DIR" ]]; then
    warn "Boot entry directory unavailable."
    exit 0
fi

# Inspect available boot entries.
shopt -s nullglob

entries=("$ENTRY_DIR"/*.conf)

if (( ${#entries[@]} == 0 )); then
    warn "No compatible boot entries found."
    exit 0
fi

for entry in "${entries[@]}"; do
    info "Detected boot entry: $(basename "$entry")"
done

# Validate our saved templates.
for template in \
    arch.conf.template \
    arch-fallback.conf.template
do
    path="$SYSTEM_DIR/boot/entries/$template"

    [[ -s "$path" ]] ||
        die "Missing boot template: $path"

    info "Generated configuration preview: $template"

    sed "s/ROOT_UUID/$ROOT_UUID/g" "$path"
done

info "Boot partition capacity:"

df -h /boot

info "Boot configuration validation completed."

# Update zswap configuration while preserving
# existing kernel arguments.

configure_zswap() {
    local entry="$1"

    [[ -f "$entry" ]] || return 0

    # Only modify entries for the expected Arch kernel.
    if ! grep -Eq \
        '^linux[[:space:]]+/vmlinuz-linux[[:space:]]*$' \
        "$entry"; then

        warn "Skipping unsupported entry: $entry"
        return 0
    fi

    # Confirm that the entry targets our root filesystem.
    if ! awk -v root="root=UUID=$ROOT_UUID" '
        $1 == "options" {
            for (i = 2; i <= NF; i++)
                if ($i == root) found = 1
        }
        END { exit !found }
    ' "$entry"; then

        warn "Root UUID mismatch: $entry"
        return 0
    fi

    # Require exactly one options line.
    if [[ "$(grep -c '^options[[:space:]]' "$entry")" != "1" ]]; then
        warn "Unexpected options format: $entry"
        return 0
    fi

    if grep -Eq \
        '^options[[:space:]].*[[:space:]]zswap\.enabled=0([[:space:]]|$)' \
        "$entry" &&
       ! grep -Eq \
        '^options[[:space:]].*[[:space:]]zswap\.enabled=[^0[:space:]]' \
        "$entry"; then

        info "Zswap already disabled: $entry"
        return 0
    fi

    info "Updating kernel arguments: $entry"

    run sudo install -d -m700 "$BACKUP_DIR"

    run sudo mkdir -p "$BACKUP_DIR/boot/loader/entries"

    run sudo cp -p "$entry" \
        "$BACKUP_DIR/boot/loader/entries/"

    # Remove existing zswap arguments and append ours.
    run sudo sed -Ei \
        '/^options[[:space:]]/ {
            s/[[:space:]]+zswap\.enabled=[^[:space:]]*//g
            s/$/ zswap.enabled=0/
        }' "$entry"
}

configure_zswap "$ENTRY_DIR/arch.conf"
configure_zswap "$ENTRY_DIR/arch-fallback.conf"

info "Kernel argument configuration completed."

# Restore backed-up kernel configuration and images.
rollback_initramfs() {
    local file
    local failed=0

    error "Attempting initramfs rollback."

    for file in \
        /etc/mkinitcpio.conf \
        /etc/mkinitcpio.d/linux.preset \
        /boot/initramfs-linux.img \
        /boot/initramfs-linux-fallback.img
    do
        if sudo test -f "$BACKUP_DIR$file"; then

            info "Restoring: $file"

            if ! sudo cp -p "$BACKUP_DIR$file" "$file"; then
                error "Failed to restore: $file"
                failed=1
            fi

        else
            warn "No previous backup for: $file"
        fi
    done

    if (( failed != 0 )); then
        error "Rollback encountered errors."
        return 1
    fi

    info "Available recovery backups restored."
}

# Restore Inspiron-specific initramfs configuration.
configure_initramfs() {

    info "Preparing initramfs configuration."

    require_command mkinitcpio
    require_command lsinitcpio

    [[ -s /boot/vmlinuz-linux ]] ||
        die "Expected Arch Linux kernel not found."

    # Validate saved configuration syntax.
    bash -n "$SYSTEM_DIR/kernel/mkinitcpio.conf"
    bash -n "$SYSTEM_DIR/kernel/linux.preset"

    # Check available boot partition capacity.
    local available

    available="$(df -B1 --output=avail /boot |
        tail -n 1 | tr -d '[:space:]')"

    [[ "$available" =~ ^[0-9]+$ ]] ||
        die "Cannot determine boot partition capacity."

    if (( available < 536870912 )); then
        die "Insufficient boot space; require at least 512 MiB free."
    fi

    # Back up existing initramfs images.
    run sudo install -d -m700 "$BACKUP_DIR"
    run sudo mkdir -p "$BACKUP_DIR/boot"

    # Preserve kernel configuration before deployment.
	for file in \
    	/etc/mkinitcpio.conf \
    	/etc/mkinitcpio.d/linux.preset
	do
    	if [[ -f "$file" ]]; then
        	run sudo mkdir -p \
            	"$BACKUP_DIR$(dirname "$file")"

        	run sudo cp -p "$file" "$BACKUP_DIR$file"
    	fi
	done

    for image in \
        initramfs-linux.img \
        initramfs-linux-fallback.img
    do
        if [[ -f "/boot/$image" ]]; then
            info "Backing up initramfs: $image"

            run sudo cp -p "/boot/$image" \
                "$BACKUP_DIR/boot/$image"
        fi
    done

    # Deploy our saved kernel configurations.
    deploy_system_file \
        "$SYSTEM_DIR/kernel/mkinitcpio.conf" \
        /etc/mkinitcpio.conf

    deploy_system_file \
        "$SYSTEM_DIR/kernel/linux.preset" \
        /etc/mkinitcpio.d/linux.preset

    # Rebuild the default and fallback images.
    info "Rebuilding initramfs images."

	if ! run sudo mkinitcpio -p linux; then

		if [[ "$DRY_RUN" == "0" ]]; then
			rollback_initramfs ||
				error "Automatic rollback failed."
		fi

		die "Initramfs generation failed. Do not reboot. Backups: $BACKUP_DIR"
	fi

    # Validate generated images after actual deployment.
    if [[ "$DRY_RUN" == "0" ]]; then

        for image in \
            initramfs-linux.img \
            initramfs-linux-fallback.img
        do
			if [[ ! -s "/boot/$image" ]] ||
				! sudo lsinitcpio "/boot/$image" >/dev/null
			then
				rollback_initramfs ||
					error "Automatic rollback failed."

				die "Invalid initramfs: $image. Do not reboot."
			fi

            info "Validated initramfs: $image"
        done

    else
        info "Image validation deferred until actual deployment."
    fi

    info "Initramfs configuration completed."
    info "Recovery backups: $BACKUP_DIR"
}

if [[ "$PROFILE" == "inspiron" ]]; then
    configure_initramfs
else
    info "Preserving existing initramfs configuration."
fi

# Restore Inspiron-specific bootloader preferences.
configure_loader() {

    info "Preparing bootloader preferences."

    # Verify the expected boot entries exist.
    for entry in arch.conf arch-fallback.conf; do
        if [[ ! -s "$ENTRY_DIR/$entry" ]]; then
            warn "Missing boot entry: $entry"
            warn "Preserving existing bootloader preferences."
            return 0
        fi
    done

    # Verify both initramfs images.
    for image in \
        initramfs-linux.img \
        initramfs-linux-fallback.img
    do
        if [[ ! -s "/boot/$image" ]]; then
            warn "Missing boot image: $image"
            warn "Preserving existing bootloader preferences."
            return 0
        fi
    done

    deploy_system_file \
        "$SYSTEM_DIR/boot/loader.conf" \
        /boot/loader/loader.conf

    info "Bootloader preferences configured."
}

if [[ "$PROFILE" == "inspiron" ]]; then
    configure_loader
else
    info "Preserving existing bootloader preferences."
fi

# Restore Inspiron-specific filesystem optimization.
configure_filesystem() {

    info "Preparing filesystem optimization."

    local root_count
    local root_source
    local root_options

    # Require exactly one root filesystem entry.
    root_count="$(awk '
        $1 !~ /^#/ && $2 == "/" { count++ }
        END { print count+0 }
    ' /etc/fstab)"

    [[ "$root_count" == "1" ]] ||
        die "Unexpected root filesystem entries in fstab."

    # Verify the root filesystem identity and type.
    root_source="$(awk '
        $1 !~ /^#/ && $2 == "/" && $3 == "ext4" {
            print $1
        }
    ' /etc/fstab)"

    [[ "$root_source" == "UUID=$ROOT_UUID" ]] ||
        die "Unsupported root filesystem configuration."

    root_options="$(awk '
        $1 !~ /^#/ && $2 == "/" { print $4 }
    ' /etc/fstab)"

    info "Current root mount options: $root_options"

    # Skip if noatime is already configured.
    if [[ ",$root_options," == *,noatime,* ]] &&
       [[ ",$root_options," != *,relatime,* ]] &&
       [[ ",$root_options," != *,strictatime,* ]] &&
       [[ ",$root_options," != *,atime,* ]]; then

        info "Root filesystem already optimized."
        return 0
    fi

    # Generate an updated fstab in memory.
    local updated_fstab

    updated_fstab="$(awk '
        BEGIN { OFS="\t" }

        $1 !~ /^#/ && $2 == "/" && $3 == "ext4" {
            count = split($4, options, ",")
            result = ""

            for (i = 1; i <= count; i++) {
                if (options[i] == "relatime" ||
                    options[i] == "strictatime" ||
                    options[i] == "atime" ||
                    options[i] == "noatime")
                    continue

                if (result != "")
                    result = result ","

                result = result options[i]
            }

            if (result != "")
                result = result ","

            $4 = result "noatime"
        }

        { print }
    ' /etc/fstab)"

    info "Proposed filesystem configuration:"
    printf '%s\n' "$updated_fstab"

    # Dry runs must not create temporary files.
    if [[ "$DRY_RUN" == "1" ]]; then
        info "Dry run: fstab deployment skipped."
        return 0
    fi

    # Create and validate a temporary configuration.
    local temporary_file

    temporary_file="$(mktemp)"

    printf '%s\n' "$updated_fstab" > "$temporary_file"

    if ! sudo findmnt --verify --tab-file "$temporary_file"; then
        rm -f "$temporary_file"
        die "Generated fstab failed validation."
    fi

    # Deploy using our existing backup mechanism.
    deploy_system_file "$temporary_file" /etc/fstab

    rm -f "$temporary_file"

    info "Filesystem optimization configured."
    info "Mount options take effect after reboot."
}

if [[ "$PROFILE" == "inspiron" ]]; then
    configure_filesystem
else
    info "Preserving existing filesystem configuration."
fi
