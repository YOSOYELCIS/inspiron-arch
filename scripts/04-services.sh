#!/usr/bin/env bash

set -euo pipefail

source "$REPO_DIR/scripts/common.sh"

info "Starting service configuration."

require_command systemctl

# Essential system services.
system_units=(
    NetworkManager.service
    bluetooth.service
)

# User-level audio services.
user_units=(
    pipewire.socket
    pipewire-pulse.socket
    wireplumber.service
)

# Enable system services.
for unit in "${system_units[@]}"; do
    info "Enabling system unit: $unit"

    run sudo systemctl enable "$unit"
done

# Enable user services.
for unit in "${user_units[@]}"; do
    info "Enabling user unit: $unit"

    run systemctl --user enable "$unit"
done

# Create standard user directories.
if command -v xdg-user-dirs-update >/dev/null 2>&1; then
    info "Initializing standard user directories."

    run xdg-user-dirs-update
else
    warn "xdg-user-dirs-update is unavailable."
fi

# Enable periodic TRIM if supported storage is detected.
# Detect discard-capable non-rotational storage.
supports_trim() {
    local device
    local device_path
    local rotational
    local discard

    for device in /sys/block/*; do

        device_path="$(readlink -f "$device")"

        # Exclude virtual block devices such as zram and loop.
        [[ "$device_path" == /sys/devices/virtual/* ]] &&
            continue

        [[ -r "$device/queue/rotational" ]] &&
        [[ -r "$device/queue/discard_max_bytes" ]] ||
            continue

        rotational="$(<"$device/queue/rotational")"
        discard="$(<"$device/queue/discard_max_bytes")"

        if [[ "$rotational" == "0" ]] &&
           (( discard > 0 )); then
            return 0
        fi

    done

    return 1
}

if supports_trim; then
    info "Discard-capable non-rotational storage detected."

    run sudo systemctl enable fstrim.timer
else
    info "No compatible SSD detected; skipping periodic TRIM."
fi

info "Service configuration completed."
info "Enabled services will initialize after reboot or login."
