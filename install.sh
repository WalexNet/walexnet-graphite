#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite
# Copyright (C) 2026 WalexNET

set -euo pipefail

SCRIPT_DIR="$(
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &&
    pwd -P
)"

source "$SCRIPT_DIR/lib/common.sh"
source "$SCRIPT_DIR/lib/detect.sh"

show_help() {
    cat <<EOF
$GRAPHITE_NAME $GRAPHITE_VERSION

Modular Linux configuration and optimization toolkit.

Usage:
    ./install.sh [OPTION]

Available options:
    -h, --help       Show this help
    -v, --version    Show Graphite version
    --detect         Detect system and hardware

License:
    GNU General Public License v3.0 or later

This development version does not modify the system.
EOF
}

main() {
    case "${1:---help}" in
        -h|--help)
            show_help
            ;;

        -v|--version)
            printf '%s %s\n' \
                "$GRAPHITE_NAME" "$GRAPHITE_VERSION"
            ;;

        --detect)
            require_non_root
            show_banner
            detect_system
            show_system_info

            printf '\n'
            log_success "System detection completed."
            ;;

        *)
            log_error "Unknown option: $1"
            show_help
            exit 1
            ;;
    esac
}

main "$@"
