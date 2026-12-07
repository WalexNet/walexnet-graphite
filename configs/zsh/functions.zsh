# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite
mkcd() { [[ $# == 1 ]] || { print -u2 'Usage: mkcd DIRECTORY'; return 1; }; mkdir -p -- "$1" && cd -- "$1"; }
ff() {
    if (( $+commands[fd] )); then command fd -- "$@"
    elif (( $+commands[fdfind] )); then command fdfind -- "$@"
    else print -u2 'Install fd or fd-find.'; return 1; fi
}
ftext() { if (( $+commands[rg] )); then command rg -- "$@"; else command grep -R -- "$@"; fi; }
