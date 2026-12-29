#!/usr/bin/env bash

# Shared functions for the Arch restoration system.

GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
RESET='\033[0m'

info() {
    printf "${GREEN}[INFO]${RESET} %s\n" "$*"
}

warn() {
    printf "${YELLOW}[WARNING]${RESET} %s\n" "$*"
}

error() {
    printf "${RED}[ERROR]${RESET} %s\n" "$*" >&2
}

die() {
    error "$*"
    exit 1
}

# Verify that a required command exists.
require_command() {
    command -v "$1" >/dev/null 2>&1 ||
        die "Required command not found: $1"
}

# Execute a command or preview it in dry-run mode.
run() {
    if [[ "${DRY_RUN:-0}" == "1" ]]; then
        printf '[DRY RUN]'
        printf ' %q' "$@"
        printf '\n'
    else
        "$@"
    fi
}

deploy_system_file() {
    local source="$1"
    local destination="$2"
    local permissions="${3:-644}"
    local backup

    [[ -f "$source" ]] ||
        die "Missing system configuration: $source"

    if [[ -L "$destination" ]]; then
        die "Destination is a symbolic link: $destination"
    fi

    if [[ -e "$destination" && ! -f "$destination" ]]; then
        die "Destination is not a regular file: $destination"
    fi

    if [[ -f "$destination" ]] &&
        cmp -s "$source" "$destination"; then

        info "Already configured: $destination"
        run sudo chmod "$permissions" "$destination"
        return
    fi

    # Preserve existing system configuration.
    if [[ -f "$destination" ]]; then
        backup="$BACKUP_DIR$destination"

        info "Backing up: $destination"

        run sudo install -d -m700 "$BACKUP_DIR"
        run sudo mkdir -p "$(dirname "$backup")"
        run sudo cp -p "$destination" "$backup"
    fi

    info "Deploying: $destination"

    run sudo install -D -o root -g root \
        -m "$permissions" "$source" "$destination"
}
