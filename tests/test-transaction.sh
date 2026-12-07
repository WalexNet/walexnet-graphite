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
transaction_run core,terminal
[[ $(cat "$HOME/.zshrc") == new && $(stat -c %a "$HOME/.zshrc") == 644 ]]
cmp "$V/LICENSE" "$HOME/.config/zsh/zsh-transient-prompt/LICENSE"
cmp "$V/transient-prompt.zsh-theme" "$HOME/.config/zsh/zsh-transient-prompt/transient-prompt.zsh-theme"
[[ ! -e "$HOME/.config/conky/test" ]]
before=$(find "$XDG_STATE_HOME/walexnet-graphite/backups" -mindepth 1 -maxdepth 1 -type d | wc -l)
transaction_run core,terminal
after=$(find "$XDG_STATE_HOME/walexnet-graphite/backups" -mindepth 1 -maxdepth 1 -type d | wc -l)
[[ "$before" == "$after" ]]
printf 'All transaction tests passed.\n'
