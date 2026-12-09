#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup transaction adoption; do source "$ROOT/lib/$lib.sh"; done
require_non_root
[[ $# == 1 && ( "$1" == --dry-run || "$1" == --apply ) ]] || die 'Usage: adopt-installation.sh --dry-run|--apply'
backup_init_state || die 'Unsafe state.'
if [[ ! -d "$GRAPHITE_BACKUP_ROOT" ]]; then log_info 'No historical snapshots.'; exit 0; fi
if [[ "$1" == --apply ]]; then backup_lock || die 'Cannot acquire lock.'
else exec {fd}< "$GRAPHITE_BACKUP_ROOT"; flock -ns "$fd" || die 'Cannot acquire read lock.'; fi
transaction_check_pending || die 'Resolve unfinished transactions first.'
plan=$(adoption_plan) || die 'Invalid historical adoption plan.'
[[ -n "$plan" ]] || { log_info 'No eligible historical files.'; exit 0; }
printf 'MODULE\tCOMPONENT\tDESTINATION\tORIGINAL\tORIGINAL_MODE\tSHA256\tMODE\tSOURCE_SNAPSHOT\n%s\n' "$plan"
if [[ "$1" == --apply ]]; then
    log_warning 'Historical snapshots cannot prove the previously installed hashes. Adoption records current matching files and earliest known originals, not necessarily pre-Graphite originals.'
    confirm 'Adopt these files?' || die 'Cancelled.'
    adoption_commit "$plan" || die 'Adoption failed. Inspect pending snapshots.'
else log_info 'Dry-run: no state or configuration changes.'; fi
