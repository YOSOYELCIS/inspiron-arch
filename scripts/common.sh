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
