#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite
# Copyright (C) 2026 WalexNET
#
# Arch / Pacman package adapter

arch_package_installed() {
    pacman -Q "$1" >/dev/null 2>&1
}

arch_package_available() {
    pacman -Si "$1" >/dev/null 2>&1
}

arch_package_version() {
    pacman -Q "$1" 2>/dev/null |
        awk '{print $2}'
}

arch_package_install() {
    (( $# > 0 )) || return 0

    log_warning "This operation may upgrade the system."

    run_root pacman -Syu --needed "$@"
}

arch_package_simulate() {
    (( $# > 0 )) || return 0

    pacman -S --needed \
        --print \
        --print-format '%n %v' \
        "$@"
}
