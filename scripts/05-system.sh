#!/usr/bin/env bash

set -euo pipefail

source "$REPO_DIR/scripts/common.sh"

SYSTEM_DIR="$REPO_DIR/system"
BACKUP_DIR="/var/backups/inspiron-arch/$(date +%Y%m%d-%H%M%S)-$$"

info "Starting system configuration."

# Compressed RAM swap.
deploy_system_file \
    "$SYSTEM_DIR/systemd/zram-generator.conf" \
    /etc/systemd/zram-generator.conf

# Memory management optimization.
deploy_system_file \
    "$SYSTEM_DIR/sysctl/99-memory.conf" \
    /etc/sysctl.d/99-memory.conf

# Regional configuration.
deploy_system_file \
    "$SYSTEM_DIR/locale/locale.conf" \
    /etc/locale.conf

deploy_system_file \
    "$SYSTEM_DIR/locale/vconsole.conf" \
    /etc/vconsole.conf

# Enable required locale.
run sudo sed -i \
    's/^#en_US.UTF-8 UTF-8$/en_US.UTF-8 UTF-8/' \
    /etc/locale.gen

run sudo locale-gen

# Restore timezone.
timezone="$(<"$SYSTEM_DIR/locale/timezone.txt")"

[[ -n "$timezone" ]] ||
    die "Timezone configuration is empty."

run sudo timedatectl set-timezone "$timezone"

# Administrative permissions.
info "Validating sudo configuration."

require_command visudo

run sudo visudo -cf "$SYSTEM_DIR/sudoers/10-wheel"

deploy_system_file \
    "$SYSTEM_DIR/sudoers/10-wheel" \
    /etc/sudoers.d/10-wheel \
    440

run sudo visudo -c

info "System configuration completed."
info "Backup location, if needed: $BACKUP_DIR"

warn "Kernel and boot configuration handled separately."
warn "Memory configuration takes effect after reboot."
