#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
for lib in common backup transaction uninstall; do source "$ROOT/lib/$lib.sh"; done
require_non_root
selected=core,terminal,editors,desktop
mode=''
while (( $# )); do
    case "$1" in
        --help) printf '%s\n' 'Usage: uninstall.sh [--status|--dry-run] [--modules core,terminal,editors,desktop]' 'Apply is disabled pending transactional uninstall.'; exit 0;;
        --status|--dry-run) [[ -z "$mode" ]] || die 'Choose one mode.'; mode=$1;;
        --apply) die 'Uninstall apply is not enabled yet.';;
        --modules) (( $# >= 2 )) || die 'Missing modules.'; selected=$2; shift;;
        *) die "Unknown option: $1";;
    esac
    shift
 done
[[ "$selected" =~ ^(core|terminal|editors|desktop)(,(core|terminal|editors|desktop))*$ ]] || die 'Invalid modules.'
backup_init_state || die 'Unsafe state.'
if [[ -d "$GRAPHITE_BACKUP_ROOT" ]]; then
    exec {fd}< "$GRAPHITE_BACKUP_ROOT"
    flock -ns "$fd" || die 'Another Graphite operation is running.'
    transaction_check_pending || die 'Resolve unfinished transactions first.'
fi
uninstall_plan "$selected" || die 'Uninstall planning failed.'
