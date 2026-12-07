#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$ROOT/lib/manifest.sh"
T=$(mktemp -d)
trap 'rm -rf -- "$T"' EXIT
export HOME="$T/home"
mkdir -p "$HOME" "$T/configs"
GRAPHITE_ROOT="$T"
cp "$ROOT/configs/manifest.tsv" "$T/configs/manifest.tsv"
while IFS=$'\t' read -r mod component cmds src dst mode status; do
    [[ "$mod" == \#* ]] && continue
    mkdir -p "$T/configs/$(dirname "$src")"
    touch "$T/configs/$src"
done < "$T/configs/manifest.tsv"
plan=$(manifest_plan core,terminal,editors)
[[ "$plan" == *'.zshrc'* && "$plan" == *'.config/bat/config'* && "$plan" != *'.config/kitty/'* ]]
plan=$(DISPLAY= WAYLAND_DISPLAY= manifest_plan desktop)
[[ "$plan" == *no-desktop-session* && "$plan" == *experimental* && "$plan" == *manual* ]]
[[ -z $(ls -A "$HOME") ]]
if manifest_plan bogus; then exit 1; fi
rm "$T/configs/zsh/zshrc"
if manifest_plan terminal; then exit 1; fi
touch "$T/configs/zsh/zshrc"
printf 'terminal\tzsh\tzsh\tzsh/zshrc\t.zshrc\t644\tready\n' >> "$T/configs/manifest.tsv"
if manifest_plan terminal; then exit 1; fi
# Remove the deliberate duplicate, then check personal destinations.
sed -i '$d' "$T/configs/manifest.tsv"
printf 'terminal\tzsh\tzsh\tzsh/zshrc\t.config/zsh/local.zsh\t644\tready\n' >> "$T/configs/manifest.tsv"
if manifest_plan terminal; then exit 1; fi
printf 'All manifest tests passed.\n' 
