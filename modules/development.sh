#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite - Development module

module_development_required() {
    printf '%s\n' \
        python \
        build-tools
}

module_development_optional() {
    printf '%s\n' \
        python-pip \
        shellcheck \
        fpc

    if [[ "$GRAPHITE_PACKAGE_BACKEND" == "debian" ]]; then
        printf '%s\n' python3-venv
    fi
}
