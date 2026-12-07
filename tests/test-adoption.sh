#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup transaction adoption; do source "$ROOT/lib/$lib.sh"; done
T=$(mktemp -d /tmp/graphite-adoption-XXXXXX); trap 'rm -rf -- "$T"' EXIT
export HOME="$T/home" XDG_STATE_HOME="$T/state"
GRAPHITE_ROOT="$T/project"; GRAPHITE_DRY_RUN=0
mkdir -p "$HOME/.vim/colors" "$GRAPHITE_ROOT/configs/test"
printf 'editors\tvim\tvim\ttest/vimrc\t.vimrc\t644\tready\neditors\tvim\tvim\ttest/color\t.vim/colors/new.vim\t644\tready\neditors\tvim\tvim\ttest/color\t.vim/colors/unknown.vim\t644\tready\n' > "$GRAPHITE_ROOT/configs/manifest.tsv"
printf original > "$HOME/.vimrc"; chmod 600 "$HOME/.vimrc"
printf current > "$GRAPHITE_ROOT/configs/test/vimrc"; printf color > "$GRAPHITE_ROOT/configs/test/color"
backup_lock; backup_begin; backup_capture .vimrc; backup_capture .vim/colors/new.vim; transaction_status completed
old=$GRAPHITE_BACKUP_DIR
install -m 644 "$GRAPHITE_ROOT/configs/test/vimrc" "$HOME/.vimrc"
install -m 644 "$GRAPHITE_ROOT/configs/test/color" "$HOME/.vim/colors/new.vim"
install -m 644 "$GRAPHITE_ROOT/configs/test/color" "$HOME/.vim/colors/unknown.vim"
plan=$(adoption_plan); [[ $(wc -l <<< "$plan") == 2 ]]; [[ -z $(registry_index) ]]
printf personal >> "$HOME/.vimrc"; [[ $(wc -l <<< "$(adoption_plan)") == 1 ]]
install -m 644 "$GRAPHITE_ROOT/configs/test/vimrc" "$HOME/.vimrc"
adoption_commit "$plan"
index=$(registry_index); [[ $(wc -l <<< "$index") == 2 ]]; [[ -z $(adoption_plan) ]]
[[ $(cat "$old/files/.vimrc") == original && $(cat "$HOME/.vimrc") == current ]]
first=$(awk -F '\t' '$3==".vimrc" {print $8}' <<< "$index")
backup_open "$first"; [[ $(cat "$GRAPHITE_BACKUP_DIR/files/.vimrc") == original ]]
[[ $(stat -c %a "$GRAPHITE_BACKUP_DIR/files/.vimrc") == 600 ]]
printf 'All adoption tests passed.\n'
