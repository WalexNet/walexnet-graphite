#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup config manifest actions preflight transaction uninstall adoption undo-uninstall; do source "$ROOT/lib/$lib.sh"; done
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
# Inject a failure after the first removal, using a function override in a subshell.
if (rm() { command rm "$@" || return 1; return 1; }; uninstall_run editors); then
    echo 'Expected uninstall failure' >&2; exit 1
fi
[[ $(registry_index) == "$index" && $(cat "$HOME/.vimrc") == v2 && -f "$HOME/.vim/colors/new.vim" ]]
# Interrupt after a real removal and check rollback and registry consistency.
if (rm() { command rm "$@" || return 1; kill -TERM "$BASHPID"; }; uninstall_run editors); then
    echo 'Expected interrupted uninstall' >&2; exit 1
fi
[[ $(registry_index) == "$index" && $(cat "$HOME/.vimrc") == v2 && -f "$HOME/.vim/colors/new.vim" ]]
uninstall_run terminal
[[ $(registry_index) == "$index" ]]
uninstall_run editors
[[ -z $(registry_index) && $(cat "$HOME/.vimrc") == original && $(stat -c %a "$HOME/.vimrc") == 600 ]]
[[ ! -e "$HOME/.vim/colors/new.vim" && -f "$HOME/.vim/colors/existing.vim" ]]
uninstall_run editors
journals=$(registry_journals)
IFS=$'\t' read -r seq undo_id <<< "${journals##*$'\n'}"
[[ -n $(undo_uninstall_plan "$undo_id") ]]
printf 'personal\n' >> "$HOME/.vimrc"
if undo_uninstall_plan "$undo_id"; then exit 1; fi
printf 'original\n' > "$HOME/.vimrc"
# Force a failure after the first restore, then verify both files and index.
if (uninstall_check_current() { return 1; }; undo_uninstall_run "$undo_id"); then exit 1; fi
[[ -z $(registry_index) && $(cat "$HOME/.vimrc") == original && ! -e "$HOME/.vim/colors/new.vim" ]]
undo_uninstall_run "$undo_id"
[[ $(cat "$HOME/.vimrc") == v2 && -f "$HOME/.vim/colors/new.vim" ]]
[[ $(wc -l <<< "$(registry_index)") == 2 ]]
if undo_uninstall_plan "$undo_id"; then exit 1; fi
uninstall_run editors
[[ -z $(registry_index) && $(cat "$HOME/.vimrc") == original && ! -e "$HOME/.vim/colors/new.vim" ]]
# Simulate a legacy snapshot and a user recreating the removed file with
# identical bytes: historical adoption must not reacquire ownership.
(
    GRAPHITE_DRY_RUN=0
    backup_begin
    backup_capture .vim/colors/new.vim
    transaction_status completed
)
cp "$GRAPHITE_ROOT/configs/test/color" "$HOME/.vim/colors/new.vim"
chmod 644 "$HOME/.vim/colors/new.vim"
[[ -z $(adoption_plan) ]]
rm -- "$HOME/.vim/colors/new.vim"
transaction_run editors
index=$(registry_index)
[[ $(wc -l <<< "$index") == 2 && $(cat "$HOME/.vimrc") == v2 ]]
printf 'personal\n' >> "$HOME/.vimrc"
rm "$HOME/.vim/colors/new.vim"
plan=$(uninstall_plan editors)
grep -Fq $'keep-modified\t.vimrc' <<< "$plan"
grep -Fq $'keep-missing\t.vim/colors/new.vim' <<< "$plan"
ln -s /dev/null "$HOME/.vim/colors/new.vim"
grep -Fq $'keep-conflict\t.vim/colors/new.vim' <<< "$(uninstall_plan editors)"
printf 'All uninstall planning tests passed.\n'
# Modified/missing/conflicting files remain registered and untouched.
uninstall_run editors
[[ $(cat "$HOME/.vimrc") == $'v2\npersonal' && -L "$HOME/.vim/colors/new.vim" && $(registry_index) == "$index" ]]
printf 'All sandbox uninstall transaction tests passed.\n'
