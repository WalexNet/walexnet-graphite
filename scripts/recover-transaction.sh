#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for library in common backup transaction; do source "$ROOT/lib/$library.sh"; done
require_non_root
[[ $# -ge 2 && $# -le 3 && $1 == --snapshot ]] || die 'Usage: recover-transaction.sh --snapshot ID [--dry-run|--apply]'
id=$2
mode=${3:---dry-run}
[[ "$mode" == --dry-run || "$mode" == --apply ]] || die 'Choose --dry-run or --apply.'
GRAPHITE_DRY_RUN=1
backup_open "$id" || die 'Invalid or missing snapshot.'
transaction_recover || die 'Recovery plan failed.'
if [[ "$mode" == --apply ]]; then
    log_warning 'Recovery can overwrite changes made after the interrupted deployment.'
    confirm 'Recover this snapshot?' || die 'Cancelled.'
    backup_lock || die 'Cannot acquire recovery lock.'
    backup_open "$id" || die 'Snapshot changed or is unavailable.'
    GRAPHITE_DRY_RUN=0
    transaction_recover || die 'Recovery failed; snapshot retained.'
    log_success 'Recovery finished.'
else
    log_info 'Dry-run: no files changed.'
fi
