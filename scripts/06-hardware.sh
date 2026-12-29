#!/usr/bin/env bash

set -euo pipefail

source "$REPO_DIR/scripts/common.sh"

info "Starting hardware detection."

require_command findmnt
require_command lsblk

read_hardware_info() {
    if [[ -r "$1" ]]; then
        cat "$1"
    else
        printf 'Unknown\n'
    fi
}

# Identify the target computer.
manufacturer="$(read_hardware_info \
    /sys/class/dmi/id/sys_vendor)"

product="$(read_hardware_info \
    /sys/class/dmi/id/product_name)"

motherboard="$(read_hardware_info \
    /sys/class/dmi/id/board_name)"

info "Manufacturer: $manufacturer"
info "Product: $product"
info "Motherboard: $motherboard"

# Identify the root filesystem.
ROOT_DEVICE="$(findmnt -nro SOURCE --mountpoint /)"
ROOT_UUID="$(findmnt -nro UUID --mountpoint /)"
ROOT_FS="$(findmnt -nro FSTYPE --mountpoint /)"

info "Root device: $ROOT_DEVICE"
info "Root UUID: $ROOT_UUID"
info "Root filesystem: $ROOT_FS"

# Identify the EFI partition mounted at /boot.
EFI_DEVICE=""
EFI_UUID=""
EFI_FS=""

if findmnt --mountpoint /boot >/dev/null 2>&1; then

    EFI_DEVICE="$(findmnt -nro SOURCE --mountpoint /boot)"
    EFI_UUID="$(findmnt -nro UUID --mountpoint /boot)"
    EFI_FS="$(findmnt -nro FSTYPE --mountpoint /boot)"

    info "Boot device: $EFI_DEVICE"
    info "Boot UUID: $EFI_UUID"
    info "Boot filesystem: $EFI_FS"

else
    warn "No separate filesystem mounted at /boot."
fi

# Identify active physical swap partitions.
mapfile -t swap_devices < <(
    lsblk -rpn -o NAME,TYPE,MOUNTPOINT |
        awk '$2 == "part" && $3 == "[SWAP]" {
            print $1
        }'
)

SWAP_DEVICE=""
SWAP_UUID=""

if (( ${#swap_devices[@]} == 1 )); then

    SWAP_DEVICE="${swap_devices[0]}"
    SWAP_UUID="$(lsblk -no UUID "$SWAP_DEVICE")"

    info "Physical swap: $SWAP_DEVICE"
    info "Swap UUID: $SWAP_UUID"

elif (( ${#swap_devices[@]} > 1 )); then
    warn "Multiple physical swap partitions detected."
else
    warn "No active physical swap partition detected."
fi

# Identify firmware boot mode.
if [[ -d /sys/firmware/efi ]]; then
    info "Boot mode: UEFI"
else
    warn "Boot mode: Legacy BIOS"
fi

# Determine whether Inspiron tuning is appropriate.
if [[ "$PROFILE" == "inspiron" ]]; then

    if [[ "$manufacturer" == "Dell Inc." ]] &&
       [[ "$product" == "Inspiron 3650" ]]; then

        info "Inspiron 3650 hardware confirmed."

    else
        die "Inspiron profile selected on unsupported hardware."
    fi

else
    info "General workstation profile selected."
    info "Inspiron-specific optimizations will be skipped."
fi

info "Hardware detection completed."

SYSTEM_DIR="$REPO_DIR/system"
BACKUP_DIR="/var/backups/inspiron-arch/$(date +%Y%m%d-%H%M%S)-$$"

# Inspiron-specific hardware configuration.
if [[ "$PROFILE" == "inspiron" ]]; then

    info "Deploying Inspiron hardware optimizations."

    # Rotational storage optimization.
    deploy_system_file \
        "$SYSTEM_DIR/udev/99-ioschedulers.rules" \
        /etc/udev/rules.d/99-ioschedulers.rules

    # Suspension workaround.
    deploy_system_file \
        "$SYSTEM_DIR/systemd/10-suspend.conf" \
        /etc/systemd/sleep.conf.d/10-suspend.conf

    info "Inspiron hardware optimizations deployed."
    info "Hardware settings take effect after reboot."

else
    info "Hardware-specific configuration skipped."
fi

