#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
base="$root/configs/starship/starship.toml"
for variant in server lightweight; do
    target="$root/configs/starship/starship-graphite-$variant.toml"
    if [[ ${1:-} == --check ]]; then
        sed "s/^palette = \"workstation\"$/palette = \"$variant\"/" "$base" | cmp - "$target"
    else
        sed "s/^palette = \"workstation\"$/palette = \"$variant\"/" "$base" > "$target"
    fi
done
