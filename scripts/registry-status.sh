#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup transaction; do source "$ROOT/lib/$lib.sh"; done
require_non_root
[[ $# == 0 || ( $# == 1 && "$1" == --index ) ]] || die 'Usage: registry-status.sh [--index]'
backup_init_state || die 'Unsafe state directory.'
# Do not create state for a read-only query.
if [[ -d "$GRAPHITE_BACKUP_ROOT" ]]; then
    exec {fd}< "$GRAPHITE_BACKUP_ROOT"
    flock -n -s "$fd" || die 'Another Graphite operation is running.'
    transaction_check_pending || die 'Resolve unfinished transactions first.'
fi
if [[ $# == 1 ]]; then registry_index; else registry_status; fi
