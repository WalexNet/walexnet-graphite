#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup config manifest actions preflight transaction uninstall; do source "$ROOT/lib/$lib.sh"; done
GRAPHITE_SANDBOX=$(mktemp -d /tmp/graphite-registry-XXXXXX)
trap 'rm -rf -- "$GRAPHITE_SANDBOX"' EXIT
T=$GRAPHITE_SANDBOX
export HOME="$T/home" XDG_STATE_HOME="$T/state" XDG_CONFIG_HOME="$T/home/.config" XDG_DATA_HOME="$T/home/.local/share" ZDOTDIR="$T/home" XDG_CACHE_HOME="$T/cache"
GRAPHITE_ROOT="$T/project"
mkdir -p "$HOME/.vim/colors" "$GRAPHITE_ROOT/configs/test"
printf 'original\n' > "$HOME/.vimrc"; chmod 600 "$HOME/.vimrc"
printf 'v1\n' > "$GRAPHITE_ROOT/configs/test/vimrc"
printf 'color\n' > "$GRAPHITE_ROOT/configs/test/color"
printf 'color\n' > "$HOME/.vim/colors/existing.vim"; chmod 644 "$HOME/.vim/colors/existing.vim"
manifest_plan() {
    printf 'candidate\teditors\tvim\ttest/vimrc\t.vimrc\n'
    printf 'candidate\teditors\tvim\ttest/color\t.vim/colors/new.vim\n'
    printf 'candidate\teditors\tvim\ttest/color\t.vim/colors/existing.vim\n'
}
[[ -z $(registry_index) ]]
transaction_run editors
index=$(registry_index)
[[ $(wc -l <<< "$index") == 2 ]]
first=$(awk -F '\t' '$3==".vimrc" {print $8}' <<< "$index")
[[ -n "$first" ]]
printf 'v2\n' > "$GRAPHITE_ROOT/configs/test/vimrc"
transaction_run editors
index=$(registry_index)
IFS=$'\t' read -r mod comp dst kind mode hash installed first2 last <<< "$(awk -F '\t' '$3==".vimrc"' <<< "$index")"
[[ "$first" == "$first2" && "$first" != "$last" && "$kind" == file && "$mode" == 600 ]]
backup_open "$first"
[[ $(cat "$GRAPHITE_BACKUP_DIR/files/.vimrc") == original ]]
[[ "$hash" == "$(sha256sum < "$HOME/.vimrc" | cut -d' ' -f1)" ]]
transaction_run editors
[[ $(registry_index) == "$index" ]]
mkdir -p "$GRAPHITE_ROOT/configs"
printf 'editors\tvim\tvim\ttest/vimrc\t.vimrc\t644\tready\neditors\tvim\tvim\ttest/color\t.vim/colors/new.vim\t644\tready\n' > "$GRAPHITE_ROOT/configs/manifest.tsv"
plan=$(uninstall_plan editors)
grep -Fq $'editors\tvim\trestore\t.vimrc' <<< "$plan"
grep -Fq $'editors\tvim\tremove\t.vim/colors/new.vim' <<< "$plan"
! grep -Fq existing.vim <<< "$plan"
! grep -Fq .vimrc <<< "$(uninstall_plan terminal)"
[[ $(cat "$HOME/.vimrc") == v2 && $(registry_index) == "$index" ]]
printf 'personal\n' >> "$HOME/.vimrc"
rm "$HOME/.vim/colors/new.vim"
plan=$(uninstall_plan editors)
grep -Fq $'keep-modified\t.vimrc' <<< "$plan"
grep -Fq $'keep-missing\t.vim/colors/new.vim' <<< "$plan"
ln -s /dev/null "$HOME/.vim/colors/new.vim"
grep -Fq $'keep-conflict\t.vim/colors/new.vim' <<< "$(uninstall_plan editors)"
printf 'All uninstall planning tests passed.\n'
