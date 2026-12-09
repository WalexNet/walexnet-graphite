#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite
# Copyright (C) 2026 WalexNET
#
# Debian / APT package adapter

debian_package_installed() {
    local status

    status="$(
        dpkg-query -W -f='${Status}' "$1" 2>/dev/null
    )" || return 1

    [[ "$status" == "install ok installed" ]]
}

debian_package_available() {
    local candidate

    candidate="$(
        LC_ALL=C apt-cache policy "$1" 2>/dev/null |
            awk '/Candidate:/ {print $2; exit}'
    )"

    [[ -n "$candidate" && "$candidate" != "(none)" ]]
}

debian_package_version() {
    dpkg-query -W -f='${Version}\n' "$1" 2>/dev/null
}

debian_package_install() {
    (( $# > 0 )) || return 0

    run_root apt-get install \
        --no-install-recommends \
        --no-remove \
        "$@"
}

debian_package_simulate() {
    (( $# > 0 )) || return 0

    apt-get --simulate install \
        --no-install-recommends \
        --no-remove \
        "$@"
}

debian_package_refresh() {
    run_root apt-get update
}
