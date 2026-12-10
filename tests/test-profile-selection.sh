#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$ROOT/lib/manifest.sh"
T=$(mktemp -d)
trap 'rm -rf -- "$T"' EXIT
GRAPHITE_ROOT=$T
mkdir -p "$T/configs/zsh/profiles"
cp "$ROOT/configs/zsh/profiles/"* "$T/configs/zsh/profiles/"
printf 'terminal\tzsh\tbash\tzsh/profiles/workstation\t.config/zsh/graphite-profile\t644\tready\n' > "$T/configs/manifest.tsv"
for profile in workstation lightweight server; do
    plan=$(GRAPHITE_PLAN_MODE=--full GRAPHITE_SELECTED_PROFILE="$profile" manifest_plan terminal)
    [[ "$plan" == $'candidate\tterminal\tzsh\tzsh/profiles/'"$profile"$'\t.config/zsh/graphite-profile' ]]
    [[ $(cat "$T/configs/zsh/profiles/$profile") == "$profile" ]]
done
[[ -z $(GRAPHITE_PLAN_MODE=--apply manifest_plan terminal) ]]
if GRAPHITE_PLAN_MODE=--full GRAPHITE_SELECTED_PROFILE=invalid manifest_plan terminal; then exit 1; fi
printf '[ OK ] Profile selection tests passed.\n'
