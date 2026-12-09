#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$ROOT/lib/common.sh"
source "$ROOT/lib/backup.sh"
source "$ROOT/lib/transaction.sh"
require_non_root
GRAPHITE_DRY_RUN=1
if [[ $# == 0 || "${1:-}" == --help ]]; then
    printf '%s\n' 'Usage: restore.sh --list | --snapshot ID [--path RELATIVE] [--dry-run|--apply]'
    exit 0
fi
if [[ $# == 1 && "$1" == --list ]]; then backup_list; exit; fi
id='' path='' mode=''
while (( $# )); do
    case "$1" in
        --snapshot) (( $# >= 2 )) || die 'Missing snapshot ID'; id="$2"; shift ;;
        --path) (( $# >= 2 )) || die 'Missing path'; path="$2"; shift ;;
        --dry-run|--apply) [[ -z "$mode" ]] || die 'Choose one mode'; mode="$1" ;;
        *) die "Unknown option: $1" ;;
    esac
    shift
done
[[ -n "$id" ]] || die 'Snapshot ID required.'
backup_open "$id" || die 'Invalid or missing snapshot.'
[[ ! -e "$GRAPHITE_BACKUP_DIR/adoption.kind" && ! -L "$GRAPHITE_BACKUP_DIR/adoption.kind" ]] || die 'Adoption journal is not a restore snapshot.'
[[ ! -e "$GRAPHITE_BACKUP_DIR/undo-uninstall.source" && ! -L "$GRAPHITE_BACKUP_DIR/undo-uninstall.source" ]] || die 'Undo journal requires registry-aware restoration.'
[[ ! -e "$GRAPHITE_BACKUP_DIR/uninstall.kind" && ! -L "$GRAPHITE_BACKUP_DIR/uninstall.kind" ]] || die 'Uninstall journal requires registry-aware restoration (not supported yet).'
if [[ -e "$GRAPHITE_BACKUP_DIR/bat-journal/ready" ]]; then
    [[ -z "$path" ]] || die 'Snapshots containing a Bat cache require full restore.'
    cache_restore || die 'Cache restore plan failed.'
fi
backup_restore "$path" || die 'Restore plan failed.'
if [[ "$mode" == --apply ]]; then
    log_warning 'Restoring may overwrite or remove current files, including changes made after the snapshot.'
    confirm 'Apply this restore plan?' || die 'Cancelled.'
    backup_lock || die 'Cannot acquire restore lock.'
    transaction_check_pending || die 'Resolve unfinished transactions before restoring another snapshot.'
    backup_open "$id" || die 'Snapshot changed or is unavailable.'
    [[ ! -e "$GRAPHITE_BACKUP_DIR/adoption.kind" && ! -L "$GRAPHITE_BACKUP_DIR/adoption.kind" ]] || die 'Adoption journal is not a restore snapshot.'
[[ ! -e "$GRAPHITE_BACKUP_DIR/undo-uninstall.source" && ! -L "$GRAPHITE_BACKUP_DIR/undo-uninstall.source" ]] || die 'Undo journal requires registry-aware restoration.'
[[ ! -e "$GRAPHITE_BACKUP_DIR/uninstall.kind" && ! -L "$GRAPHITE_BACKUP_DIR/uninstall.kind" ]] || die 'Uninstall journal requires registry-aware restoration (not supported yet).'
    if [[ -e "$GRAPHITE_BACKUP_DIR/transaction.status" || -L "$GRAPHITE_BACKUP_DIR/transaction.status" ]]; then
        [[ -f "$GRAPHITE_BACKUP_DIR/transaction.status" && ! -L "$GRAPHITE_BACKUP_DIR/transaction.status" ]] || die 'Unsafe transaction status.'
        case "$(cat -- "$GRAPHITE_BACKUP_DIR/transaction.status")" in
            completed|rolled-back|recovered) ;;
            *) die 'Incomplete transaction. Use scripts/recover-transaction.sh.' ;;
        esac
    fi
    journals=$(registry_journals) || die 'Cannot validate registry.'
    [[ -z "$journals" ]] || die 'Generic restore is disabled while registry journals exist; use registry-aware undo for uninstalls.'
    GRAPHITE_DRY_RUN=0
    cache_restore || die 'Cache restore failed.'
    backup_restore "$path" || die 'Restore failed; some entries may already have been restored.'
    log_success 'Restore completed.'
else
    log_info 'Dry-run: no files changed.'
fi
