#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Shared human-readable interface language.
menu_language() {
    case "${GRAPHITE_LANG:-${LC_ALL:-${LC_MESSAGES:-${LANG:-en}}}}" in
        es|es_*|es-*) printf 'es\n' ;;
        *) printf 'en\n' ;;
    esac
}

menu_text() {
    if [[ $(menu_language) == es ]]; then printf '%s\n' "$2"; else printf '%s\n' "$1"; fi
}
