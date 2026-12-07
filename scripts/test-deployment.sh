#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
GRAPHITE_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup config manifest actions preflight transaction; do source "$GRAPHITE_ROOT/lib/$lib.sh"; done
[[ $# == 2 && $1 == --modules ]] || { echo "Usage: $0 --modules core,terminal,editors" >&2; exit 2; }
GRAPHITE_SANDBOX=$(mktemp -d /tmp/graphite-deploy-XXXXXX)
cleanup() {
    local rc=$?
    if (( rc == 0 )); then
        rm -rf -- "$GRAPHITE_SANDBOX"
    else
        printf 'Sandbox retained for diagnosis: %s\n' "$GRAPHITE_SANDBOX" >&2
    fi
}
trap cleanup EXIT
export HOME="$GRAPHITE_SANDBOX/home" XDG_STATE_HOME="$GRAPHITE_SANDBOX/state"
export XDG_CONFIG_HOME="$HOME/.config" XDG_DATA_HOME="$HOME/.local/share" ZDOTDIR="$HOME" XDG_CACHE_HOME="$GRAPHITE_SANDBOX/cache"
mkdir -p "$HOME"
transaction_run "$2"
printf 'Sandbox validated; temporary files will be removed.\n'
