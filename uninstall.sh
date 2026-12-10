#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
for lib in common backup transaction uninstall compatibility fonts shell; do source "$ROOT/lib/$lib.sh"; done
require_non_root
selected=core,terminal,editors,desktop
mode=''
while (( $# )); do
    case "$1" in
        --help) printf '%s\n' 'Usage: uninstall.sh [--status|--dry-run|--apply] [--modules core,terminal,editors,desktop]' 'Apply requires interactive confirmation.'; exit 0;;
        --status|--dry-run|--apply) [[ -z "$mode" ]] || die 'Choose one mode.'; mode=$1;;
        --modules) (( $# >= 2 )) || die 'Missing modules.'; selected=$2; shift;;
        *) die "Unknown option: $1";;
    esac
    shift
 done
[[ "$selected" =~ ^(core|terminal|editors|desktop)(,(core|terminal|editors|desktop))*$ ]] || die 'Invalid modules.'
if [[ "$mode" == --apply ]]; then
    uninstall_run "$selected" 1 apply || die 'Uninstall cancelled or failed.'
    if [[ ",$selected," == *,core,* ]]; then
        report=$(compatibility_status) || die 'Configuration uninstall completed; compatibility status failed.'
        if [[ -n "$report" ]]; then
            printf '%s\n' "$report"
            confirm 'Remove Graphite-managed compatibility links (separate operation)?' || die 'Configuration uninstall completed; compatibility links retained.'
            compatibility_remove || die 'Configuration uninstall completed; compatibility link removal failed.'
        fi
    fi
    if [[ ",$selected," == *,terminal,* ]]; then
        report=$(shell_status) || die 'Login shell status failed.'
        if [[ -n "$report" ]]; then
            printf '%s\n' "$report"
            confirm 'Restore original login shell?' || die 'Login shell retained.'
            shell_remove || die 'Login shell restoration failed.'
        fi
    fi
    if [[ ",$selected," == *,desktop,* ]]; then
        report=$(fonts_status) || die 'Font status failed.'
        if [[ -n "$report" ]]; then
            printf '%s\n' "$report"
            confirm 'Remove Graphite-managed font bundle?' || die 'Font bundle retained.'
            fonts_remove || die 'Font removal failed.'
        fi
    fi
    exit 0
fi
backup_init_state || die 'Unsafe state.'
if [[ -d "$GRAPHITE_BACKUP_ROOT" ]]; then
    exec {fd}< "$GRAPHITE_BACKUP_ROOT"
    flock -ns "$fd" || die 'Another Graphite operation is running.'
    transaction_check_pending || die 'Resolve unfinished transactions first.'
fi
uninstall_plan "$selected" 1 || die 'Uninstall planning failed.'
if [[ ",$selected," == *,core,* ]]; then
    report=$(compatibility_status) || die 'Compatibility status failed.'
    if [[ -n "$report" ]]; then
        printf '\nCompatibility links (separate operation):\n%s\n' "$report"
    fi
fi

if [[ ",$selected," == *,terminal,* ]]; then shell_status || die 'Login shell status failed.'; fi
if [[ ",$selected," == *,desktop,* ]]; then fonts_status || die 'Font status failed.'; fi
