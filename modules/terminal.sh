#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite - Terminal module

module_terminal_required() {
    printf '%s\n' zsh
}

module_terminal_optional() {
    printf '%s\n' \
        starship \
        fastfetch \
        zsh-autosuggestions \
        zsh-syntax-highlighting
}
