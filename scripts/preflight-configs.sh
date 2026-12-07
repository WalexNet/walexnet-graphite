#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
GRAPHITE_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup config manifest actions preflight; do
    source "$GRAPHITE_ROOT/lib/$lib.sh"
done
[[ $# == 2 && $1 == --modules ]] || { printf 'Usage: %s --modules core,terminal,editors,desktop\n' "$0" >&2; exit 2; }
preflight_configs "$2"
