# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite
if [[ -t 1 && -z ${SSH_CONNECTION:-} ]]; then
    if [[ ${SHOW_FASTFETCH:-false} == true ]] && (( $+commands[fastfetch] )); then graphite_fetch; fi
    if [[ ${SHOW_FORTUNE:-false} == true ]] && (( $+commands[fortune] && $+commands[cowsay] )); then fortune | cowsay; fi
fi
