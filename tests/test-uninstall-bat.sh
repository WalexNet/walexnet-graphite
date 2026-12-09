#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup config manifest actions preflight transaction uninstall undo-uninstall; do source "$ROOT/lib/$lib.sh"; done
GRAPHITE_SANDBOX=$(mktemp -d /tmp/graphite-uninstall-bat-XXXXXX)
trap 'rm -rf -- "$GRAPHITE_SANDBOX"' EXIT
T=$GRAPHITE_SANDBOX
export HOME="$T/home" XDG_STATE_HOME="$T/state" XDG_CONFIG_HOME="$T/home/.config" XDG_DATA_HOME="$T/home/.local/share" ZDOTDIR="$T/home" XDG_CACHE_HOME="$T/cache"
unset BAT_CACHE_PATH
GRAPHITE_ROOT="$T/project"
mkdir -p "$HOME/.config/bat/themes" "$XDG_CACHE_HOME/bat" "$T/bin" "$GRAPHITE_ROOT/configs/test"
printf 'personal config\n' > "$HOME/.config/bat/config"
printf 'personal theme\n' > "$HOME/.config/bat/themes/personal.tmTheme"
printf 'unrelated\n' > "$XDG_CACHE_HOME/bat/keep"
printf 'graphite config\n' > "$GRAPHITE_ROOT/configs/test/config"
printf 'graphite theme\n' > "$GRAPHITE_ROOT/configs/test/theme"
printf 'core\tbat\tbat\ttest/config\t.config/bat/config\t644\tready\ncore\tbat\tbat\ttest/theme\t.config/bat/themes/walexnet-graphite.tmTheme\t644\tready\n' > "$GRAPHITE_ROOT/configs/manifest.tsv"
cat > "$T/bin/bat" <<'SH'
#!/bin/sh
case "$*" in
 'cache --build')
   [ "${FAIL_BAT:-0}" = 0 ] || exit 1
   ls "$BAT_CONFIG_DIR/themes" > "$BAT_CACHE_PATH/mock"
   ;;
 '--list-themes')
   [ "${FAIL_PUBLISH:-0}" = 0 ] || case "$BAT_CACHE_PATH" in */cache/bat) exit 1;; esac
   sed 's/\.tmTheme$//' "$BAT_CACHE_PATH/mock" ;;
 *) exit 2;;
esac
SH
chmod +x "$T/bin/bat"; export PATH="$T/bin:$PATH"
manifest_plan() {
    printf 'candidate\tcore\tbat\ttest/config\t.config/bat/config\n'
    printf 'candidate\tcore\tbat\ttest/theme\t.config/bat/themes/walexnet-graphite.tmTheme\n'
}
transaction_run core
index=$(registry_index)
grep -q graphite "$XDG_CACHE_HOME/bat/mock"
# Public/default plan remains deferred; sandbox opt-in can execute.
grep -q defer-bat-cache <<< "$(uninstall_plan core)"
grep -q $'restore\t.config/bat/config' <<< "$(uninstall_plan core 1)"
printf 'modified\n' >> "$HOME/.config/bat/config"
grep -q $'defer-bat-cache\t.config/bat/themes/' <<< "$(uninstall_plan core 1)"
cp "$GRAPHITE_ROOT/configs/test/config" "$HOME/.config/bat/config"
if FAIL_BAT=1 uninstall_run core 1; then echo 'Expected build failure' >&2; exit 1; fi
[[ $(registry_index) == "$index" && -f "$HOME/.config/bat/themes/walexnet-graphite.tmTheme" ]]
grep -q graphite "$XDG_CACHE_HOME/bat/mock"
if FAIL_PUBLISH=1 uninstall_run core 1; then echo 'Expected publish verification failure' >&2; exit 1; fi
[[ $(registry_index) == "$index" && -f "$HOME/.config/bat/themes/walexnet-graphite.tmTheme" ]]
grep -q graphite "$XDG_CACHE_HOME/bat/mock"
uninstall_run core 1
[[ -z $(registry_index) && $(cat "$HOME/.config/bat/config") == 'personal config' ]]
[[ ! -e "$HOME/.config/bat/themes/walexnet-graphite.tmTheme" && -f "$HOME/.config/bat/themes/personal.tmTheme" ]]
[[ $(cat "$XDG_CACHE_HOME/bat/mock") == personal.tmTheme && $(cat "$XDG_CACHE_HOME/bat/keep") == unrelated ]]
journals=$(registry_journals)
IFS=$'\t' read -r seq undo_id <<< "${journals##*$'\n'}"
printf 'later theme\n' > "$HOME/.config/bat/themes/later.tmTheme"
if FAIL_PUBLISH=1 undo_uninstall_run "$undo_id"; then exit 1; fi
[[ -z $(registry_index) && ! -e "$HOME/.config/bat/themes/walexnet-graphite.tmTheme" ]]
[[ $(cat "$XDG_CACHE_HOME/bat/mock") == personal.tmTheme ]]
undo_uninstall_run "$undo_id"
[[ $(wc -l <<< "$(registry_index)") == 2 ]]
grep -q later "$XDG_CACHE_HOME/bat/mock"
grep -q graphite "$XDG_CACHE_HOME/bat/mock"
uninstall_run core 1
transaction_run core
grep -q graphite "$XDG_CACHE_HOME/bat/mock"
printf 'All Bat uninstall sandbox tests passed.\n'
