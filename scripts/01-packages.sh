#!/usr/bin/env bash

set -euo pipefail

source "$REPO_DIR/scripts/common.sh"

NATIVE_LIST="$REPO_DIR/packages/explicit.txt"
FOREIGN_LIST="$REPO_DIR/packages/foreign.txt"

info "Starting package installation."

[[ -s "$NATIVE_LIST" ]] ||
    die "Native package inventory is missing or empty."

[[ -f "$FOREIGN_LIST" ]] ||
    die "Foreign package inventory is missing."

# Load explicitly installed native packages.
mapfile -t native_packages < "$NATIVE_LIST"

info "Native packages: ${#native_packages[@]}"

# Synchronize repositories and perform a full upgrade.
run sudo pacman -Syu

# Install native packages and their dependencies.
run sudo pacman -S --needed "${native_packages[@]}"

info "Native package installation completed."

# Install supported AUR packages.
while IFS= read -r package; do
    [[ -z "$package" ]] && continue

    if pacman -Q "$package" >/dev/null 2>&1; then
        info "$package is already installed."
        continue
    fi

    case "$package" in
        visual-studio-code-bin)
            build_dir="$HOME/src/aur/$package"

            run mkdir -p "$HOME/src/aur"

            if [[ ! -d "$build_dir" ]]; then
                run git clone \
                    "https://aur.archlinux.org/$package.git" \
                    "$build_dir"
            else
                run git -C "$build_dir" pull --ff-only
            fi

            warn "Review the AUR build files before installation."

            run bash -c 'cd "$1" && makepkg -si' \
                bash "$build_dir"
            ;;
        *)
            die "Unsupported foreign package: $package"
            ;;
    esac

done < "$FOREIGN_LIST"

info "Package installation stage completed."
