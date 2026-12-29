#!/usr/bin/env bash

set -euo pipefail

# Determine the repository location.
REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

source "$REPO_DIR/scripts/common.sh"

DRY_RUN=0
PROFILE="general"

# Process command-line arguments.
for arg in "$@"; do
    case "$arg" in
        --dry-run)
            DRY_RUN=1
            ;;
        --general)
            PROFILE="general"
            ;;
        --inspiron)
            PROFILE="inspiron"
            ;;
        --help|-h)
            echo "Usage: ./setup.sh [OPTIONS]"
            echo
            echo "  --general    General Arch workstation"
            echo "  --inspiron   Inspiron-specific configuration"
            echo "  --dry-run    Preview installation"
            echo "  --help       Display this message"
            exit 0
            ;;
        *)
            die "Unknown argument: $arg"
            ;;
    esac
done

export REPO_DIR DRY_RUN PROFILE

# Prevent execution as root.
if [[ "$EUID" -eq 0 ]]; then
    die "Run this script as a regular user, not root."
fi

# Validate the operating system.
[[ -r /etc/os-release ]] ||
    die "Cannot identify operating system."

source /etc/os-release

[[ "${ID:-}" == "arch" ]] ||
    die "This script requires Arch Linux."

# Validate hardware compatibility before installation.
if [[ "$PROFILE" == "inspiron" ]]; then

    [[ -r /sys/class/dmi/id/sys_vendor ]] ||
        die "Cannot identify system manufacturer."

    [[ -r /sys/class/dmi/id/product_name ]] ||
        die "Cannot identify system model."

    vendor="$(</sys/class/dmi/id/sys_vendor)"
    model="$(</sys/class/dmi/id/product_name)"

    if [[ "$vendor" != "Dell Inc." ]] ||
       [[ "$model" != "Inspiron 3650" ]]; then

        die "Inspiron profile is incompatible with this computer."
    fi

    info "Hardware compatibility verified."
fi

# Verify required commands.
require_command pacman
require_command git
require_command sudo

echo
echo "======================================"
echo "     INSPIRON ARCH RESTORATION"
echo "======================================"
echo

info "Operating system: $PRETTY_NAME"
info "Repository: $REPO_DIR"
info "Installation profile: $PROFILE"
info "Current user: $USER"

if [[ "$DRY_RUN" == "1" ]]; then
    warn "Dry-run mode enabled."
fi

info "Preflight checks passed."

# Stage 1: Package installation.
bash "$REPO_DIR/scripts/01-packages.sh"

# Stage 2: Custom software compilation.
bash "$REPO_DIR/scripts/02-build.sh"

# Stage 3: User configuration deployment.
bash "$REPO_DIR/scripts/03-dotfiles.sh"

# Stage 4: Service configuration.
bash "$REPO_DIR/scripts/04-services.sh"

# Stage 5: System configuration.
bash "$REPO_DIR/scripts/05-system.sh"

# Stage 6: Hardware configuration.
bash "$REPO_DIR/scripts/06-hardware.sh"

# Stage 7: Boot configuration.
bash "$REPO_DIR/scripts/07-boot.sh"

# Stage 8: Installation verification.
bash "$REPO_DIR/scripts/08-verify.sh"

if [[ "$DRY_RUN" == "1" ]]; then
    info "Restoration dry run completed."
    info "No deployment changes were applied."
else
    info "Restoration stages completed."
    info "Review verification results before rebooting."
fi
