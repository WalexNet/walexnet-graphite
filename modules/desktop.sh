#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite - Desktop module

module_desktop_required() {
    return 0
}

module_desktop_optional() {
    printf '%s\n' \
        geany \
        lazarus \
        conky

    case "${GRAPHITE_SELECTED_PROFILE:-custom}" in
        lightweight)
            printf '%s\n' xfce4-terminal
            ;;

        workstation)
            printf '%s\n' kitty
            ;;
    esac
}
