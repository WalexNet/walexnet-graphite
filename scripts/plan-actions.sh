#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
GRAPHITE_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$GRAPHITE_ROOT/lib/manifest.sh"
source "$GRAPHITE_ROOT/lib/actions.sh"
[[ $# == 2 && $1 == --modules ]] || { printf 'Usage: %s --modules core,terminal,editors\n' "$0" >&2; exit 2; }
actions_plan "$2"
