#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
(( EUID != 0 )) || { echo 'Run as a regular user.' >&2; exit 1; }
# Start with a clean environment: no inherited user-specific application paths.
if [[ ${1:-} != --isolated ]]; then
    IFS=: read -r -a path_entries <<< "$PATH"
    [[ "$PATH" != :* && "$PATH" != *: && "$PATH" != *::* ]] || { echo 'Use an absolute PATH without empty entries.' >&2; exit 1; }
    for entry in "${path_entries[@]}"; do [[ "$entry" == /* ]] || { echo 'Use an absolute PATH.' >&2; exit 1; }; done
    exec env -i PATH="$PATH" LANG=C.UTF-8 TERM=xterm-256color /bin/bash "$ROOT/tests/test-integration-real.sh" --isolated
fi
[[ $# == 1 ]] || exit 1
for lib in common backup config manifest actions preflight transaction uninstall undo-uninstall; do source "$ROOT/lib/$lib.sh"; done
export GRAPHITE_SANDBOX=$(mktemp -d /tmp/graphite-integration-XXXXXX)
trap 'rm -rf -- "$GRAPHITE_SANDBOX"' EXIT
T=$GRAPHITE_SANDBOX
export HOME="$T/home" XDG_STATE_HOME="$T/state" XDG_CONFIG_HOME="$T/home/.config" XDG_DATA_HOME="$T/home/.local/share" ZDOTDIR="$T/home" XDG_CACHE_HOME="$T/cache" XDG_RUNTIME_DIR="$T/runtime"
# Only enables desktop manifest selection; no graphical process is started.
export DISPLAY=:9876
mkdir -m 700 -p "$HOME" "$XDG_RUNTIME_DIR" "$XDG_CACHE_HOME" "$HOME/.config/zsh" "$HOME/.config/kitty" "$HOME/.config/bat/themes"
cd "$HOME"
selected=core,terminal,editors,desktop
plan=$(transaction_plan "$selected")
[[ -n "$plan" ]] || die 'No installed applications eligible for integration.'
manifest_plan "$selected"
# Seed one preexisting original for every component; all other managed files start absent.
declare -A seeded=() originals=()
while IFS=$'\t' read -r component src dst; do
    if [[ ! ${seeded[$component]+x} ]]; then
        seeded[$component]=1; originals[$dst]=1
        if [[ "$dst" == */* ]]; then mkdir -p -- "$HOME/${dst%/*}"; fi
        printf '# original integration fixture\n' > "$HOME/$dst"
        chmod 600 "$HOME/$dst"
    fi
done <<< "$plan"
printf 'personal zsh\n' > "$HOME/.config/zsh/local.zsh"
printf 'personal kitty\n' > "$HOME/.config/kitty/local.conf"
if [[ ${seeded[bat]+x} ]]; then
    sed 's/WalexNET Graphite/Integration Personal/g' "$ROOT/configs/bat/themes/walexnet-graphite.tmTheme" > "$HOME/.config/bat/themes/integration-personal.tmTheme"
fi
check_personal() {
    [[ $(cat "$HOME/.config/zsh/local.zsh") == 'personal zsh' && $(cat "$HOME/.config/kitty/local.conf") == 'personal kitty' ]]
    if [[ ${seeded[bat]+x} ]]; then [[ -f "$HOME/.config/bat/themes/integration-personal.tmTheme" ]]; fi
}
check_installed() {
    local component src dst source_path index
    index=$(registry_index)
    [[ $(wc -l <<< "$index") == $(wc -l <<< "$plan") ]]
    while IFS=$'\t' read -r component src dst; do
        case "$src" in vendor/*) source_path="$ROOT/$src";; *) source_path="$ROOT/configs/$src";; esac
        cmp -- "$source_path" "$HOME/$dst"
        [[ $(stat -c %a "$HOME/$dst") == 644 ]]
        awk -F '\t' -v p="$dst" '$3==p {found=1} END{exit !found}' <<< "$index"
    done <<< "$plan"
    check_personal
}
check_uninstalled() {
    local component src dst
    [[ -z $(registry_index) ]]
    while IFS=$'\t' read -r component src dst; do
        if [[ ${originals[$dst]+x} ]]; then
            [[ $(cat "$HOME/$dst") == '# original integration fixture' && $(stat -c %a "$HOME/$dst") == 600 ]]
        else [[ ! -e "$HOME/$dst" && ! -L "$HOME/$dst" ]]; fi
    done <<< "$plan"
    check_personal
}
check_bat() {
    local expected=$1 cmd themes
    [[ ${seeded[bat]+x} ]] || { echo '[SKIP] Real Bat unavailable'; return 0; }
    cmd=$(actions_bat_command)
    themes=$(env BAT_CONFIG_PATH=/dev/null BAT_CONFIG_DIR="$HOME/.config/bat" BAT_CACHE_PATH="$XDG_CACHE_HOME/bat" "$cmd" --list-themes)
    grep -Fxq integration-personal <<< "$themes"
    if [[ $expected == present ]]; then grep -Fxq walexnet-graphite <<< "$themes"; else ! grep -Fxq walexnet-graphite <<< "$themes"; fi
}
transaction_run "$selected"
check_installed
check_bat present
if [[ ${seeded[vim]+x} ]]; then
    vim -i NONE -n -es -u "$HOME/.vimrc" -c 'if !&relativenumber || get(g:, "colors_name", "") !=# "walexnet-graphite" | cquit | endif' -c 'qa!'
    echo '[ OK ] Real Vim loaded theme and relative numbering'
else echo '[SKIP] Real Vim unavailable'; fi
if [[ ${seeded[zsh]+x} ]]; then
    for file in "$HOME/.zshrc" "$HOME/.config/zsh/"*.zsh "$HOME/.config/zsh/zsh-transient-prompt/transient-prompt.zsh-theme"; do
        [[ $file != */local.zsh ]] || continue
        zsh -f -n "$file"
    done
    echo '[ OK ] Real Zsh syntax checks'
else echo '[SKIP] Real Zsh unavailable'; fi
if [[ ${seeded[starship]+x} ]]; then
    for file in "$HOME/.config/"starship*.toml; do STARSHIP_CONFIG="$file" starship prompt > "$T/prompt"; [[ -s "$T/prompt" ]]; done
    echo '[ OK ] Real Starship prompt rendering'
else echo '[SKIP] Real Starship unavailable'; fi
before=$(registry_journals)
transaction_run "$selected"
[[ $(registry_journals) == "$before" ]]
uninstall_run "$selected" 1
check_uninstalled
check_bat absent
journals=$(registry_journals)
IFS=$'\t' read -r seq id <<< "${journals##*$'\n'}"
undo_uninstall_run "$id"
check_installed
check_bat present
uninstall_run "$selected" 1
check_uninstalled
before=$(registry_journals)
uninstall_run "$selected" 1
[[ $(registry_journals) == "$before" ]]
transaction_run "$selected"
check_installed
check_bat present
echo 'All real-configuration integration lifecycle checks passed (available applications only).'
