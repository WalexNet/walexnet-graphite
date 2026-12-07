#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$ROOT/lib/common.sh"
source "$ROOT/lib/backup.sh"
TEST_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEST_ROOT"' EXIT
export HOME="$TEST_ROOT/home" XDG_STATE_HOME="$TEST_ROOT/state"
mkdir -p "$HOME/.config/micro"
printf 'original\n' > "$HOME/.zshrc"
chmod 640 "$HOME/.zshrc"
ln -s missing-target "$HOME/.vimrc"
GRAPHITE_DRY_RUN=1
backup_begin
backup_capture .zshrc
[[ ! -e "$XDG_STATE_HOME" ]]
GRAPHITE_DRY_RUN=0
backup_begin
backup_capture .zshrc
backup_capture .vimrc
backup_capture .config/micro/settings.json
printf 'modified\n' > "$HOME/.zshrc"
backup_capture .zshrc
rm "$HOME/.vimrc"
printf 'new\n' > "$HOME/.vimrc"
printf 'new\n' > "$HOME/.config/micro/settings.json"
id="${GRAPHITE_BACKUP_DIR##*/}"
backup_open "$id"
GRAPHITE_DRY_RUN=1
backup_restore
[[ $(cat "$HOME/.zshrc") == modified ]]
[[ -f "$HOME/.config/micro/settings.json" ]]
GRAPHITE_DRY_RUN=0
backup_restore .zshrc
[[ $(cat "$HOME/.zshrc") == original ]]
[[ $(stat -c %a "$HOME/.zshrc") == 640 ]]
[[ -f "$HOME/.vimrc" && ! -L "$HOME/.vimrc" ]]
backup_restore
[[ -L "$HOME/.vimrc" && $(readlink "$HOME/.vimrc") == missing-target ]]
[[ ! -e "$HOME/.config/micro/settings.json" ]]
! backup_capture .config/dms/settings.json
! backup_capture .config/micro/../../outside
mkdir "$TEST_ROOT/outside"
ln -s "$TEST_ROOT/outside" "$HOME/.config/kitty"
! backup_capture .config/kitty/kitty.conf
! backup_open ../invalid
printf 'All backup tests passed.\n'
