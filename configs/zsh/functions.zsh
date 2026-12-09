# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite
mkcd() { [[ $# == 1 ]] || { print -u2 'Usage: mkcd DIRECTORY'; return 1; }; mkdir -p -- "$1" && cd -- "$1"; }
ff() {
    if (( $+commands[fd] )); then command fd -- "$@"
    elif (( $+commands[fdfind] )); then command fdfind -- "$@"
    else print -u2 'Install fd or fd-find.'; return 1; fi
}
ftext() { if (( $+commands[rg] )); then command rg -- "$@"; else command grep -R -- "$@"; fi; }

# Use the installed Graphite assets; never assume image support over SSH.
graphite_fetch() {
    local dir="${GRAPHITE_FASTFETCH_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch}"
    local -a logo
    (( $+commands[fastfetch] )) || { print -u2 'Fastfetch is not installed.'; return 127; }
    [[ -r "$dir/config.jsonc" ]] || { print -u2 "Missing configuration: $dir/config.jsonc"; return 1; }
    if [[ -t 1 && -z ${SSH_CONNECTION:-} && -z ${SSH_TTY:-} && ${TERM:-} == xterm-kitty && -n ${KITTY_WINDOW_ID:-} && -r "$dir/walexnet-graphite.png" ]]; then
        logo=(--logo-type kitty-direct --logo "$dir/walexnet-graphite.png" --logo-width 35 --logo-padding-right 4)
    elif [[ -t 1 && -r "$dir/walexnet-graphite.txt" ]]; then
        logo=(--logo-type file --logo "$dir/walexnet-graphite.txt")
    else
        logo=(--logo-type none)
    fi
    command fastfetch --config "$dir/config.jsonc" "${logo[@]}" "$@"
}
