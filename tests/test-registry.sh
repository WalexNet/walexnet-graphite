#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup config manifest actions preflight transaction; do source "$ROOT/lib/$lib.sh"; done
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
# A journal written before a failure must never become part of the index.
printf 'v3\n' > "$GRAPHITE_ROOT/configs/test/vimrc"
original_fn=$(declare -f registry_record)
eval "${original_fn/registry_record ()/registry_record_real ()}"
registry_record() { registry_record_real "$@" || return 1; return 1; }
if transaction_run editors; then exit 1; fi
[[ $(registry_index) == "$index" && $(cat "$HOME/.vimrc") == v2 ]]
eval "$original_fn"
printf 'personal\n' >> "$HOME/.vimrc"
rm "$HOME/.vim/colors/new.vim"
status=$(registry_status)
grep -Fq $'editors\tvim\tmodified\t.vimrc' <<< "$status"
grep -Fq $'editors\tvim\tmissing\t.vim/colors/new.vim' <<< "$status"
! grep -Fq existing.vim <<< "$status"
ln -s /dev/null "$HOME/.vim/colors/new.vim"
grep -Fq $'editors\tvim\tconflict\t.vim/colors/new.vim' <<< "$(registry_status)"
printf 'All registry tests passed.\n'
