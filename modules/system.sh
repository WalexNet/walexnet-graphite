#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite - System module

module_system_required() {
    return 0
}

module_system_optional() {
    printf '%s\n' \
        smartmontools \
        nvme-cli

    if [[ "$GRAPHITE_INIT" == "systemd" ]]; then
        printf '%s\n' zram-generator
    fi

    if [[ "$GRAPHITE_PACKAGE_BACKEND" == "arch" ]]; then
        printf '%s\n' pacman-contrib
    fi
}
