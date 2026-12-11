#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite
# Copyright (C) 2026 WalexNET
#
# Common library

GRAPHITE_ROOT="$(
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." &&
    pwd -P
)"

source "$GRAPHITE_ROOT/lib/language.sh"

GRAPHITE_NAME="WalexNET Graphite"
GRAPHITE_VERSION="$(cat "$GRAPHITE_ROOT/VERSION")"

GRAPHITE_DRY_RUN="${GRAPHITE_DRY_RUN:-1}"

# Terminal colors
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    C_RESET=$'\033[0m'
    C_INFO=$'\033[38;2;138;172;196m'
    C_SUCCESS=$'\033[38;2;69;196;176m'
    C_WARNING=$'\033[38;2;229;192;123m'
    C_ERROR=$'\033[38;2;255;112;67m'
    C_BOLD=$'\033[1m'
else
    C_RESET=""
    C_INFO=""
    C_SUCCESS=""
    C_WARNING=""
    C_ERROR=""
    C_BOLD=""
fi

log_info() {
    printf '%s[INFO]%s %s\n' \
        "$C_INFO" "$C_RESET" "$*"
}

log_success() {
    printf '%s[ OK ]%s %s\n' \
        "$C_SUCCESS" "$C_RESET" "$*"
}

log_warning() {
    printf '%s[WARN]%s %s\n' \
        "$C_WARNING" "$C_RESET" "$*" >&2
}

log_error() {
    printf '%s[FAIL]%s %s\n' \
        "$C_ERROR" "$C_RESET" "$*" >&2
}

die() {
    log_error "$*"
    exit 1
}

section() {
    printf '\n%s%s%s\n' \
        "$C_BOLD" "$*" "$C_RESET"

    printf '%s\n' \
        '--------------------------------------------------'
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

require_command() {
    command_exists "$1" ||
        die "Required command not found: $1"
}

require_non_root() {
    if (( EUID == 0 )); then
        die "Run Graphite as a regular user, not as root."
    fi
}

print_command() {
    printf '  '
    printf '%q ' "$@"
    printf '\n'
}

run() {
    if [[ "$GRAPHITE_DRY_RUN" == "1" ]]; then
        log_info "Dry-run:"
        print_command "$@"
    else
        "$@"
    fi
}

run_root() {
    if (( EUID == 0 )); then
        run "$@"
    else
        run sudo "$@"
    fi
}

confirm() {
    local answer

    read -r -p "$1 $(menu_text '[y/N]' '[s/N]'): " answer || return 1

    case "$answer" in
        y|Y|yes|YES|s|S|si|SI|sí|Sí)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

show_banner() {
    printf '\n'
    printf '%s%s%s\n' \
        "$C_SUCCESS" \
        "$GRAPHITE_NAME" \
        "$C_RESET"

    printf 'Version: %s\n' "$GRAPHITE_VERSION"
    printf '%s\n' \
        '--------------------------------------------------'
}
