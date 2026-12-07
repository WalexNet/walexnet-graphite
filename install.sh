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
source "$SCRIPT_DIR/lib/packages.sh"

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
    --packages       Audit package availability

License:
    GNU General Public License v3.0 or later

This development version does not modify the system.
EOF
}

audit_packages() {
    section "Package management"

    printf '%-24s %s\n' \
        "Package manager:" "$GRAPHITE_PACKAGE_MANAGER" \
        "Package backend:" "$GRAPHITE_PACKAGE_BACKEND"

    section "Core packages"

    package_report \
        zsh \
        starship \
        fastfetch \
        eza \
        bat \
        fzf \
        zoxide \
        curl \
        git \
        zsh-autosuggestions \
        zsh-syntax-highlighting

    section "Editors"

    package_report \
        micro \
        vim \
        geany

    section "Development packages"

    package_report \
        python \
        python-pip \
        build-tools \
        shellcheck \
        jq \
        fpc \
        lazarus

    section "Networking packages"

    package_report \
        ssh-client \
        dns-tools \
        iproute \
        iperf3 \
        tcpdump \
        nmap

    section "Desktop packages"

    package_report \
        kitty \
        xfce4-terminal \
        conky

    section "System packages"

    package_report \
        zram-generator \
        smartmontools \
        nvme-cli

    printf '\n'

    log_success "Package audit completed."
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

        --packages)
            require_non_root

            show_banner
            detect_system
            packages_init
            audit_packages
            ;;

        *)
            log_error "Unknown option: $1"
            show_help
            exit 1
            ;;

    esac
}

main "$@"
