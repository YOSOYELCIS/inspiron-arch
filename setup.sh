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

info "Implemented installation stages completed."

warn "Remaining installation modules are not implemented yet."
