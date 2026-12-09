#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$ROOT/lib/common.sh"
source "$ROOT/lib/backup.sh"
source "$ROOT/lib/config.sh"
source "$ROOT/lib/preflight.sh"
T=$(mktemp -d)
trap 'rm -rf -- "$T"' EXIT
export HOME="$T/home" XDG_CONFIG_HOME="$T/home/.config" XDG_DATA_HOME="$T/home/.local/share" XDG_STATE_HOME="$T/state" ZDOTDIR="$T/home"
GRAPHITE_ROOT="$T/project"
mkdir -p "$HOME" "$GRAPHITE_ROOT/configs/test" "$T/outside"
printf 'new\n' > "$GRAPHITE_ROOT/configs/test/source"
manifest_plan() {
    printf 'candidate\tcore\tbat\ttest/source\t.config/bat/config\n'
    printf 'candidate\tdesktop\txfce-terminal\ttest/source\t.local/share/xfce4/terminal/colorschemes/walexnet-graphite.theme\n'
    printf 'experimental\tdesktop\tconky-minimal\ttest/missing\t.config/conky/walexnet-graphite-minimal.conf\n'
}
actions_plan() { :; }
for p in .config/bat/config .config/bat/themes/walexnet-graphite.tmTheme .local/share/xfce4/terminal/colorschemes/walexnet-graphite.theme; do backup_path_allowed "$p"; done
for p in .config/bat/other .local/share/xfce4/terminal/colorschemes/other.theme .config/dms/settings.json .config/hypr/hyprland.conf .config/bat/../dms/settings.json; do
    if backup_path_allowed "$p"; then exit 1; fi
done
preflight_configs core,desktop
[[ -z $(ls -A "$HOME") && ! -e "$XDG_STATE_HOME" ]]
if XDG_CONFIG_HOME="$T/custom" preflight_configs core; then exit 1; fi
mkdir -p "$HOME/.config"
ln -s "$T/outside" "$HOME/.config/bat"
if preflight_configs core; then exit 1; fi
rm "$HOME/.config/bat"
mkdir "$HOME/.config/bat"
ln -s "$T/outside/file" "$HOME/.config/bat/config"
if preflight_configs core; then exit 1; fi
rm "$HOME/.config/bat/config"
GRAPHITE_DRY_RUN=0
backup_begin
config_install_file test/source .config/bat/config
config_install_file test/source .local/share/xfce4/terminal/colorschemes/walexnet-graphite.theme
backup_restore
[[ ! -e "$HOME/.config/bat/config" && ! -e "$HOME/.local/share/xfce4/terminal/colorschemes/walexnet-graphite.theme" ]]
printf 'All preflight tests passed.\n'
