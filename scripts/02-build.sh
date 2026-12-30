#!/usr/bin/env bash

set -euo pipefail

source "$REPO_DIR/scripts/common.sh"

BUILD_ROOT="$HOME/.cache/inspiron-arch/build"

# Upstream source repositories.
declare -A repositories=(
    [dwm]="https://git.suckless.org/dwm"
    [st]="https://git.suckless.org/st"
    [dmenu]="https://git.suckless.org/dmenu"
)

info "Starting custom software compilation."

require_command git

if [[ "${DRY_RUN:-0}" != "1" ]]; then
    require_command make
    require_command gcc
fi

run mkdir -p "$BUILD_ROOT"

# Reconstruct suckless programs.
for app in dwm st dmenu; do

    info "Preparing $app."

    config_dir="$REPO_DIR/suckless/$app"

    [[ -s "$config_dir/version.txt" ]] ||
        die "Missing upstream version for $app."

    [[ -s "$config_dir/config.h" ]] ||
        die "Missing configuration for $app."

    commit="$(<"$config_dir/version.txt")"

    [[ "$commit" =~ ^[0-9a-f]{40}$ ]] ||
        die "Invalid commit identifier for $app."

    build_dir="$BUILD_ROOT/$app"

    info "Upstream commit: $commit"

    # Create a clean, temporary source checkout.
    run rm -rf -- "$build_dir"

    run git clone "${repositories[$app]}" "$build_dir"

    run git -C "$build_dir" checkout --detach "$commit"

    # Apply our source modifications if present.
    if [[ -s "$config_dir/custom.patch" ]]; then
        info "Applying custom patch for $app."

        run git -C "$build_dir" apply --check \
            "$config_dir/custom.patch"

        run git -C "$build_dir" apply \
            "$config_dir/custom.patch"
    fi

    # Restore our customized configuration.
    run cp "$config_dir/config.h" "$build_dir/config.h"

    # Compile and install.
    run make -C "$build_dir" -j"$(nproc)"

    run sudo make -C "$build_dir" install

    info "$app installation completed."

done

# Compile our own C programs.
for app in statusbar keyhelp; do

    info "Building custom program: $app"

    source_dir="$REPO_DIR/programs/$app"
    build_dir="$BUILD_ROOT/$app"

    [[ -f "$source_dir/Makefile" ]] ||
        die "Missing Makefile for $app."

    run rm -rf -- "$build_dir"
    run cp -r "$source_dir" "$build_dir"

    run make -C "$build_dir" clean
    run make -C "$build_dir" -j"$(nproc)"
    run sudo make -C "$build_dir" install

    info "$app installation completed."

done

# Install our custom power menu.
info "Installing power menu."

run sudo install -Dm755 \
    "$REPO_DIR/scripts/powermenu.sh" \
    /usr/local/bin/powermenu

info "Custom software installation stage completed."
