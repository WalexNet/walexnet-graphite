#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
"$root/scripts/generate-starship.sh" --check
if command -v starship >/dev/null; then
    for config in "$root"/configs/starship/*.toml; do
        STARSHIP_CONFIG="$config" starship prompt >/dev/null
    done
else
    printf 'SKIP: Starship runtime unavailable\n'
fi
if command -v zsh >/dev/null; then
    for config in "$root"/configs/zsh/*.zsh "$root/configs/zsh/zshrc"; do zsh -n "$config"; done
else
    printf 'SKIP: Zsh runtime unavailable\n'
fi
printf 'All Starship generation checks passed.\n'
