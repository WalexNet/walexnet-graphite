#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite - Core module

module_core_required() {
    printf '%s\n' \
        curl \
        git \
        fzf
}

module_core_optional() {
    printf '%s\n' \
        eza \
        bat \
        zoxide \
        jq \
        tree
}
