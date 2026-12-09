#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup config manifest actions preflight transaction; do source "$ROOT/lib/$lib.sh"; done
GRAPHITE_SANDBOX=$(mktemp -d /tmp/graphite-transaction-XXXXXX)
trap 'rm -rf -- "$GRAPHITE_SANDBOX"' EXIT
T="$GRAPHITE_SANDBOX"
export HOME="$T/home" XDG_STATE_HOME="$T/state" XDG_CONFIG_HOME="$T/home/.config" XDG_DATA_HOME="$T/home/.local/share" ZDOTDIR="$T/home" XDG_CACHE_HOME="$T/cache"
GRAPHITE_ROOT="$T/project"
mkdir -p "$HOME" "$T/bin" "$GRAPHITE_ROOT/configs/test" "$GRAPHITE_ROOT/vendor/zsh-transient-prompt"
printf 'old\n' > "$HOME/.zshrc"; chmod 600 "$HOME/.zshrc"
printf 'new\n' > "$GRAPHITE_ROOT/configs/test/source"
V="$GRAPHITE_ROOT/vendor/zsh-transient-prompt"
printf 'license\n' > "$V/LICENSE"; printf 'plugin\n' > "$V/transient-prompt.zsh-theme"
(cd "$V" && sha256sum LICENSE transient-prompt.zsh-theme > SHA256SUMS)
cat > "$T/bin/bat" <<'SH'
#!/bin/sh
if [ "$*" = '--list-themes' ]; then printf 'walexnet-graphite\n'; exit 0; fi
[ "$*" = 'cache --build' ] && [ -d "$BAT_CACHE_PATH" ] || exit 2
printf 'cache' > "$BAT_CACHE_PATH/mock"
if [ "${SIGNAL_BAT:-0}" = 1 ]; then kill -TERM "$PPID"; exit 0; fi
[ "${FAIL_BAT:-0}" = 0 ]
SH
chmod +x "$T/bin/bat"; export PATH="$T/bin:$PATH"
manifest_plan() {
    printf 'candidate\tterminal\tzsh\ttest/source\t.zshrc\n'
    printf 'candidate\tcore\tbat\ttest/source\t.config/bat/config\n'
    printf 'candidate\tcore\tbat\ttest/source\t.config/bat/themes/walexnet-graphite.tmTheme\n'
    printf 'experimental\tdesktop\tconky-minimal\ttest/source\t.config/conky/test\n'
}
# Fail in post-install, after all five targets have been written.
if FAIL_BAT=1 transaction_run core,terminal; then exit 1; fi
[[ $(cat "$HOME/.zshrc") == old && $(stat -c %a "$HOME/.zshrc") == 600 ]]
[[ ! -e "$HOME/.config/bat/config" && ! -e "$HOME/.config/zsh/zsh-transient-prompt/LICENSE" ]]
[[ ! -e "$HOME/.config" ]]
grep -qx rolled-back "$T/state/walexnet-graphite/backups/"*/transaction.status
# SIGTERM during post-install must roll back, too.
rc=0
SIGNAL_BAT=1 transaction_run core,terminal || rc=$?
[[ "$rc" == 143 && $(cat "$HOME/.zshrc") == old && ! -e "$HOME/.config" ]]
# Fail on the second actual move; restoration must still work.
mv() {
    if [[ ${*: -1} == "$HOME/.config/bat/config" && ${*: -2:1} == *'.graphite-install-'* ]]; then return 1; fi
    command mv "$@"
}
if transaction_run core,terminal; then exit 1; fi
unset -f mv
[[ $(cat "$HOME/.zshrc") == old && ! -e "$HOME/.config/bat/config" ]]
mkdir -p "$XDG_CACHE_HOME/bat"
printf old-cache > "$XDG_CACHE_HOME/bat/mock"
printf unrelated > "$XDG_CACHE_HOME/bat/keep"
# Fail after cache replacement, so rollback must restore both configurations and cache.
cache_prepare_publish_original=$(declare -f cache_prepare_publish)
eval "${cache_prepare_publish_original/cache_prepare_publish ()/cache_prepare_publish_real ()}"
cache_prepare_publish() { cache_prepare_publish_real "$@" || return 1; return 1; }
if transaction_run core,terminal; then exit 1; fi
[[ $(cat "$HOME/.zshrc") == old && $(cat "$XDG_CACHE_HOME/bat/mock") == old-cache ]]
[[ $(cat "$XDG_CACHE_HOME/bat/keep") == unrelated ]]
eval "$cache_prepare_publish_original"
unset -f cache_prepare_publish_real
transaction_run core,terminal
[[ $(cat "$XDG_CACHE_HOME/bat/mock") == cache ]]
[[ $(cat "$XDG_CACHE_HOME/bat/keep") == unrelated ]]
[[ $(cat "$HOME/.zshrc") == new && $(stat -c %a "$HOME/.zshrc") == 644 ]]
cmp "$V/LICENSE" "$HOME/.config/zsh/zsh-transient-prompt/LICENSE"
cmp "$V/transient-prompt.zsh-theme" "$HOME/.config/zsh/zsh-transient-prompt/transient-prompt.zsh-theme"
[[ ! -e "$HOME/.config/conky/test" ]]
before=$(find "$XDG_STATE_HOME/walexnet-graphite/backups" -mindepth 1 -maxdepth 1 -type d | wc -l)
transaction_run core,terminal
after=$(find "$XDG_STATE_HOME/walexnet-graphite/backups" -mindepth 1 -maxdepth 1 -type d | wc -l)
[[ "$before" == "$after" ]]
# Restore the latest successful transaction's original cache.
for status in "$XDG_STATE_HOME/walexnet-graphite/backups/"*/transaction.status; do
    if grep -qx completed "$status"; then GRAPHITE_BACKUP_DIR=${status%/*}; fi
done
GRAPHITE_DRY_RUN=0
cache_restore
[[ $(cat "$XDG_CACHE_HOME/bat/mock") == old-cache && $(cat "$XDG_CACHE_HOME/bat/keep") == unrelated ]]
if BAT_CACHE_PATH="$T/other" cache_target; then exit 1; fi
mv "$XDG_CACHE_HOME/bat" "$T/real-cache"
ln -s "$T/real-cache" "$XDG_CACHE_HOME/bat"
if cache_target; then exit 1; fi
# Exercise the explicit apply branch with a temporary HOME (never the real HOME).
if (( EUID != 0 )); then
    rm -- "$XDG_CACHE_HOME/bat"
    mv "$T/real-cache" "$XDG_CACHE_HOME/bat"
    printf 'changed again\n' > "$GRAPHITE_ROOT/configs/test/source"
    (unset GRAPHITE_SANDBOX; transaction_run core,terminal apply)
    [[ $(cat "$HOME/.zshrc") == 'changed again' ]]
fi
printf 'All transaction tests passed.\n' 
