#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup transaction uninstall undo-uninstall; do source "$ROOT/lib/$lib.sh"; done
require_non_root
[[ $# -ge 2 && $# -le 3 && $1 == --snapshot ]] || die 'Usage: undo-uninstall.sh --snapshot ID [--dry-run|--apply]'
case ${3:---dry-run} in
    --apply) undo_uninstall_run "$2" apply || die 'Undo cancelled or failed.'; exit 0;;
    --dry-run) ;;
    *) die 'Invalid mode.';;
esac
backup_init_state || die 'Unsafe state.'
[[ -d "$GRAPHITE_BACKUP_ROOT" ]] || die 'No snapshots.'
exec {fd}< "$GRAPHITE_BACKUP_ROOT"
flock -ns "$fd" || die 'Another Graphite operation is running.'
transaction_check_pending || die 'Resolve unfinished transactions first.'
plan=$(undo_uninstall_plan "$2") || die 'Undo plan rejected; no files changed.'
[[ -n "$plan" ]] || die 'Empty undo plan.'
printf 'MODULE\tCOMPONENT\tDESTINATION\tORIGINAL_TYPE\tORIGINAL_MODE\tINSTALLED_SHA256\tINSTALLED_MODE\n%s\n' "$plan"
