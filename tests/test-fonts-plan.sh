#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$ROOT/lib/fonts.sh"
T=$(mktemp -d)
trap 'rm -rf -- "$T"' EXIT
export HOME="$T/home"
mkdir -p "$HOME"
command() {
    if [[ "$*" == '-v fc-list' ]]; then [[ ${HAVE_FC:-1} == 1 ]];
    else builtin command "$@"; fi
}
fc-list() {
    [[ "$*" == '--format=%{family}\n' ]] || return 1
    [[ ${FAIL_FC:-0} == 0 ]] || return 1
    printf '%s\n' "${FAMILIES:-}"
}
[[ $(HAVE_FC=0 fonts_plan) == $'missing-tool\tfontconfig' ]]
[[ $(FAMILIES='DejaVu Sans Mono' fonts_plan) == $'install\tJetBrainsMono Nerd Font Mono' ]]
[[ $(FAMILIES='Symbols Nerd Font Mono' fonts_plan) == $'install\tJetBrainsMono Nerd Font Mono' ]]
[[ $(FAMILIES='FiraCode Nerd Font Mono' fonts_plan) == $'existing\tFiraCode Nerd Font Mono' ]]
[[ $(FAMILIES=$'FiraCode Nerd Font Mono\nJetBrainsMono Nerd Font Mono,JetBrainsMono NFM' fonts_plan) == $'existing\tJetBrainsMono Nerd Font Mono' ]]
if FAIL_FC=1 fonts_plan; then echo 'Expected font inventory failure' >&2; exit 1; fi
[[ -z $(find "$HOME" -mindepth 1 -print -quit) ]]
printf '[ OK ] Font planner tests passed.\n'
