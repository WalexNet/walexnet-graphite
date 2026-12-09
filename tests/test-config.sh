#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$ROOT/lib/common.sh"
source "$ROOT/lib/backup.sh"
source "$ROOT/lib/config.sh"
TEST_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEST_ROOT"' EXIT
export HOME="$TEST_ROOT/home" XDG_STATE_HOME="$TEST_ROOT/state"
GRAPHITE_ROOT="$TEST_ROOT/project"
mkdir -p "$HOME" "$GRAPHITE_ROOT/configs/test"
printf 'new\n' > "$GRAPHITE_ROOT/configs/test/config"
printf 'old\n' > "$HOME/.zshrc"
chmod 640 "$HOME/.zshrc"
GRAPHITE_DRY_RUN=1
config_install_file test/config .zshrc
config_install_file test/config .config/micro/settings.json
[[ $(cat "$HOME/.zshrc") == old && ! -e "$HOME/.config" && ! -e "$XDG_STATE_HOME" ]]
GRAPHITE_DRY_RUN=0
if config_install_file test/config .zshrc; then exit 1; fi
backup_begin
config_install_file test/config .zshrc
config_install_file test/config .config/micro/settings.json 600
[[ $(cat "$HOME/.zshrc") == new && $(stat -c %a "$HOME/.config/micro/settings.json") == 600 ]]
config_install_file test/config .zshrc
[[ $(wc -l < "$GRAPHITE_BACKUP_DIR/manifest.tsv") == 2 ]]
[[ $(cat "$GRAPHITE_BACKUP_DIR/files/.zshrc") == old ]]
mkdir "$TEST_ROOT/outside"
ln -s "$TEST_ROOT/outside" "$HOME/.config/kitty"
ln -s "$TEST_ROOT/outside/file" "$HOME/.vimrc"
for path in .config/dms/settings.json .config/kitty/kitty.conf .vimrc .config/micro/../../outside; do
    if config_install_file test/config "$path"; then exit 1; fi
done
if config_install_file ../config .zshrc; then exit 1; fi
if config_install_file test/missing .zshrc; then exit 1; fi
if config_install_file test/config .zshrc 777; then exit 1; fi
backup_restore
[[ $(cat "$HOME/.zshrc") == old && $(stat -c %a "$HOME/.zshrc") == 640 && ! -e "$HOME/.config/micro/settings.json" ]]
printf 'All configuration tests passed.\n'
