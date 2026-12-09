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

# Valid module selection.

plan=$(manifest_plan core,terminal,editors)

[[ "$plan" == *'.zshrc'* &&
   "$plan" == *'.config/bat/config'* &&
   "$plan" != *'.config/kitty/'* ]]

plan=$(manifest_plan terminal)
[[ "$plan" == *'.zshrc'* ]]

# Valid modules without configuration manifest entries.

manifest_plan development,networking > /dev/null

# Desktop session detection.

plan=$(DISPLAY= WAYLAND_DISPLAY= manifest_plan desktop)

[[ "$plan" == *no-desktop-session* &&
   "$plan" == *experimental* &&
   "$plan" == *manual* ]]

# Planning must not modify HOME.

[[ -z $(ls -A "$HOME") ]]

# Reject invalid and retired modules.

for selection in \
    bogus \
    system \
    core,system \
    system,terminal
do
    if manifest_plan "$selection"; then
        printf 'FAIL: Invalid module selection accepted: %s\n' \
            "$selection" >&2
        exit 1
    fi
done

# Reject missing configuration sources.

rm "$T/configs/zsh/zshrc"

if manifest_plan terminal; then
    exit 1
fi

touch "$T/configs/zsh/zshrc"

# Reject duplicate destinations.

printf 'terminal\tzsh\tzsh\tzsh/zshrc\t.zshrc\t644\tready\n' \
    >> "$T/configs/manifest.tsv"

if manifest_plan terminal; then
    exit 1
fi

# Remove the deliberate duplicate, then check personal destinations.

sed -i '$d' "$T/configs/manifest.tsv"

printf 'terminal\tzsh\tzsh\tzsh/zshrc\t.config/zsh/local.zsh\t644\tready\n' \
    >> "$T/configs/manifest.tsv"

if manifest_plan terminal; then
    exit 1
fi

printf 'All manifest tests passed.\n'
