#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for library in common backup transaction; do source "$ROOT/lib/$library.sh"; done
T=$(mktemp -d /tmp/graphite-recovery-XXXXXX)
trap 'rm -rf -- "$T"' EXIT
export HOME="$T/home" XDG_STATE_HOME="$T/state"
mkdir -p "$HOME" "$T/outside"
GRAPHITE_DRY_RUN=0
# Symlinked state and HOME are refused.
ln -s "$T/outside" "$XDG_STATE_HOME"
if backup_begin; then exit 1; fi
[[ -z $(ls -A "$T/outside") ]]
rm -- "$XDG_STATE_HOME"
ln -s "$HOME" "$T/linked-home"
if (HOME="$T/linked-home" backup_begin); then exit 1; fi
# Lock contention uses a second independently opened file descriptor.
(
    backup_lock
    if (backup_lock); then exit 1; fi
)
# Simulate a terminated process after snapshots but before the first write.
printf 'original\n' > "$HOME/.zshrc"
backup_begin
backup_capture .zshrc
transaction_status preparing
if transaction_check_pending; then exit 1; fi
GRAPHITE_DRY_RUN=1
transaction_recover
[[ $(cat "$GRAPHITE_BACKUP_DIR/transaction.status") == preparing ]]
GRAPHITE_DRY_RUN=0
(backup_lock; transaction_recover)
[[ $(cat "$GRAPHITE_BACKUP_DIR/transaction.status") == aborted ]]
transaction_check_pending
# Simulate interruption after writing both a previous file and an absent file.
backup_begin
backup_capture .zshrc
backup_capture .config/micro/settings.json
transaction_record_dirs $'zsh\tunused\t.zshrc\nmicro\tunused\t.config/micro/settings.json'
transaction_status deploying
printf 'changed\n' > "$HOME/.zshrc"
mkdir -p "$HOME/.config/micro"
printf 'new\n' > "$HOME/.config/micro/settings.json"
printf 'unrelated\n' > "$HOME/.config/micro/keep"
if transaction_check_pending; then exit 1; fi
GRAPHITE_DRY_RUN=1
transaction_recover
[[ $(cat "$HOME/.zshrc") == changed && -f "$HOME/.config/micro/settings.json" ]]
GRAPHITE_DRY_RUN=0
(backup_lock; transaction_recover)
[[ $(cat "$HOME/.zshrc") == original && ! -e "$HOME/.config/micro/settings.json" ]]
[[ -f "$HOME/.config/micro/keep" ]]
[[ $(cat "$GRAPHITE_BACKUP_DIR/transaction.status") == recovered ]]
transaction_check_pending
id=${GRAPHITE_BACKUP_DIR##*/}
mkdir -p "$T/other-home"
if (HOME="$T/other-home" backup_open "$id"); then exit 1; fi
printf 'All recovery tests passed.\n'
