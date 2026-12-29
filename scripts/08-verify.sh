#!/usr/bin/env bash

set -euo pipefail

source "$REPO_DIR/scripts/common.sh"

PASS_COUNT=0
WARN_COUNT=0
FAIL_COUNT=0
SKIP_COUNT=0

# Verification reporting functions.
pass() {
    printf "${GREEN}[PASS]${RESET} %s\n" "$*"
    PASS_COUNT=$((PASS_COUNT + 1))
}

warning() {
    printf "${YELLOW}[WARN]${RESET} %s\n" "$*"
    WARN_COUNT=$((WARN_COUNT + 1))
}

fail() {
    printf "${RED}[FAIL]${RESET} %s\n" "$*"
    FAIL_COUNT=$((FAIL_COUNT + 1))
}

skip() {
    printf '[SKIP] %s\n' "$*"
    SKIP_COUNT=$((SKIP_COUNT + 1))
}

section() {
    printf '\n===== %s =====\n' "$*"
}

check() {
    local description="$1"
    shift

    if "$@" >/dev/null 2>&1; then
        pass "$description"
    else
        fail "$description"
    fi
}

info "Starting installation verification."

if [[ "$DRY_RUN" == "1" ]]; then
    warn "Dry run: inspecting the existing system."
    warn "Planned installation changes have not been applied."
fi

# Verify installed packages.
section "PACKAGE VERIFICATION"

for inventory in explicit.txt foreign.txt; do

    while IFS= read -r package; do
        [[ -z "$package" ]] && continue

        check "Package: $package" pacman -Q "$package"

    done < "$REPO_DIR/packages/$inventory"

done

# Verify custom executables.
section "CUSTOM SOFTWARE"

for app in \
    dwm st dmenu dmenu_run dmenu_path \
    stest statusbar keyhelp powermenu
do
    check "Executable: $app" \
        test -x "/usr/local/bin/$app"
done

# Verify user configurations.
section "USER CONFIGURATION"

for file in .bashrc .bash_profile .nanorc .xinitrc .fehbg; do

    check "Dotfile: $file" \
        cmp -s "$REPO_DIR/dotfiles/$file" "$HOME/$file"

done

check "Wallpaper" cmp -s \
    "$REPO_DIR/dotfiles/wallpapers/arch-gruvbox.png" \
    "$HOME/arch-gruvbox.png"

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

for file in \
    rofi/config.rasi \
    rofimoji.rc \
    Mousepad/accels.scm \
    Thunar/accels.scm \
    Thunar/uca.xml \
    btop/btop.conf \
    gtk-3.0/settings.ini \
    xfce4/xfconf/xfce-perchannel-xml/thunar.xml \
    mimeapps.list \
    pavucontrol.ini \
    user-dirs.dirs
do
    check "Configuration: $file" \
        cmp -s "$REPO_DIR/dotfiles/$file" \
        "$CONFIG_HOME/$file"
done

check "Flameshot configuration" cmp -s \
    <(sed "s|__HOME__|$HOME|g" \
        "$REPO_DIR/dotfiles/flameshot/flameshot.ini") \
    "$CONFIG_HOME/flameshot/flameshot.ini"

check "VS Code settings" cmp -s \
    "$REPO_DIR/dotfiles/Code/settings.json" \
    "$CONFIG_HOME/Code/User/settings.json"

# Verify enabled services.
section "SYSTEM SERVICES"

for unit in \
    NetworkManager.service \
    bluetooth.service
do
    check "Enabled: $unit" \
        systemctl is-enabled --quiet "$unit"
done

for unit in \
    pipewire.socket \
    pipewire-pulse.socket \
    wireplumber.service
do
    check "User enabled: $unit" \
        systemctl --user is-enabled --quiet "$unit"
done

# Verify persistent memory configuration.
section "MEMORY CONFIGURATION"

check "Zram configuration" cmp -s \
    "$REPO_DIR/system/systemd/zram-generator.conf" \
    /etc/systemd/zram-generator.conf

check "Memory sysctl configuration" cmp -s \
    "$REPO_DIR/system/sysctl/99-memory.conf" \
    /etc/sysctl.d/99-memory.conf

# Runtime settings may require reboot.
if [[ "$(sysctl -n vm.swappiness)" == "133" ]]; then
    pass "Runtime swappiness: 133"
else
    warning "Runtime swappiness differs; check after reboot."
fi

if swapon --show --noheadings --raw --output NAME |
    grep '^/dev/zram' >/dev/null
then
    pass "Zram swap active"
else
    warning "Zram not active; check after reboot."
fi

if [[ -r /sys/module/zswap/parameters/enabled ]]; then

    if [[ "$(< /sys/module/zswap/parameters/enabled)" == "N" ]]; then
        pass "Runtime zswap disabled"
    else
        warning "Zswap active; check boot arguments and reboot."
    fi

else
    skip "Zswap runtime parameter unavailable."
fi

# Verify filesystem configuration.
section "FILESYSTEM AND BOOT"

check "Filesystem table validation" findmnt --verify

if [[ "$PROFILE" == "inspiron" ]]; then

    check "Initramfs configuration" cmp -s \
        "$REPO_DIR/system/kernel/mkinitcpio.conf" \
        /etc/mkinitcpio.conf

    check "Kernel preset" cmp -s \
        "$REPO_DIR/system/kernel/linux.preset" \
        /etc/mkinitcpio.d/linux.preset

    check "Default initramfs exists" \
        test -s /boot/initramfs-linux.img

    check "Fallback initramfs exists" \
        test -s /boot/initramfs-linux-fallback.img

    check "Bootloader preferences" cmp -s \
        "$REPO_DIR/system/boot/loader.conf" \
        /boot/loader/loader.conf

else
    skip "Inspiron-specific kernel and boot configuration."
fi

# Verify hardware-specific configuration.
section "HARDWARE OPTIMIZATIONS"

if [[ "$PROFILE" == "inspiron" ]]; then

    check "Storage scheduler configuration" cmp -s \
        "$REPO_DIR/system/udev/99-ioschedulers.rules" \
        /etc/udev/rules.d/99-ioschedulers.rules

    check "Suspension configuration" cmp -s \
        "$REPO_DIR/system/systemd/10-suspend.conf" \
        /etc/systemd/sleep.conf.d/10-suspend.conf

    root_options="$(findmnt -nro OPTIONS --mountpoint /)"

    if [[ ",$root_options," == *,noatime,* ]]; then
        pass "Root filesystem mounted with noatime"
    else
        warning "Root noatime not active; check after reboot."
    fi

else
    skip "Inspiron-specific hardware optimizations."
fi

# Display verification summary.
section "VERIFICATION SUMMARY"

TOTAL=$((PASS_COUNT + WARN_COUNT + FAIL_COUNT + SKIP_COUNT))

printf "${GREEN}Passed:   %d${RESET}\n" "$PASS_COUNT"
printf "${YELLOW}Warnings: %d${RESET}\n" "$WARN_COUNT"
printf "${RED}Failed:   %d${RESET}\n" "$FAIL_COUNT"
printf 'Skipped:  %d\n' "$SKIP_COUNT"
printf 'Total:    %d\n' "$TOTAL"

if (( FAIL_COUNT > 0 )); then

    if [[ "$DRY_RUN" == "1" ]]; then
        warn "Existing system differs from planned configuration."
    else
        die "Installation verification encountered failures."
    fi

elif (( WARN_COUNT > 0 )); then
    warn "Verification completed with warnings."
else
    info "All applicable verification checks passed."
fi
