#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Undo only the most recent committed registry journal, if it is an uninstall.
undo_uninstall_plan() (
    local id=$1 journals seq latest previous index row mod comp dst kind orig hash mode extra first last src current
    journals=$(registry_journals) || return 1
    [[ -n "$journals" ]] || return 1
    IFS=$'\t' read -r seq latest <<< "${journals##*$'\n'}"
    [[ "$id" == "$latest" ]] || { log_error 'Only the latest committed registry journal can be undone.' >&2; return 1; }
    backup_open "$id" || return 1
    local source_dir=$GRAPHITE_BACKUP_DIR
    [[ -f "$source_dir/uninstall.kind" && ! -L "$source_dir/uninstall.kind" && $(cat "$source_dir/uninstall.kind") == uninstall ]] || return 1
    previous=$(registry_index "$((seq-1))") || return 1
    index=$(registry_index) || return 1
    while IFS=$'\t' read -r mod comp dst kind orig hash mode extra; do
        [[ "$kind" == removed && -z "$extra" ]] || return 1
        row=$(awk -F '\t' -v p="$dst" '$3==p' <<< "$previous") || return 1
        [[ -n "$row" && -z $(awk -F '\t' -v p="$dst" '$3==p' <<< "$index") ]] || return 1
        IFS=$'\t' read -r mod comp dst kind orig hash mode first last <<< "$row"
        backup_check_path "$dst" || return 1
        src="$source_dir/files/$dst"
        backup_safe_directory_path "${src%/*}" || return 1
        [[ -f "$src" && ! -L "$src" && -O "$src" && $(stat -c %a -- "$src") == "$mode" ]] || return 1
        current=$(sha256sum < "$src") || return 1
        [[ ${current%% *} == "$hash" ]] || return 1
        if [[ "$kind" == absent ]]; then
            [[ ! -e "$HOME/$dst" && ! -L "$HOME/$dst" ]] || return 1
        else
            backup_open "$first" || return 1
            src="$GRAPHITE_BACKUP_DIR/files/$dst"
            backup_safe_directory_path "${src%/*}" || return 1
            [[ -f "$src" && ! -L "$src" && -O "$src" && $(stat -c %a -- "$src") == "$orig" ]] || return 1
            [[ -f "$HOME/$dst" && ! -L "$HOME/$dst" && -O "$HOME/$dst" && $(stat -c %a -- "$HOME/$dst") == "$orig" ]] || return 1
            cmp -s -- "$src" "$HOME/$dst" || return 1
        fi
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$mod" "$comp" "$dst" "$kind" "$orig" "$hash" "$mode"
    done < "$source_dir/registry.tsv"
)

undo_uninstall_run() (
    local execution_mode=${2:-sandbox}
    local id=$1 plan mod comp dst kind orig hash mode snapshot state=preparing journals seq latest bat_changed=0
    require_non_root
    uninstall_execution_guard "$execution_mode" || return 1
    backup_lock || return 1
    transaction_check_pending || return 1
    plan=$(undo_uninstall_plan "$id") || return 1
    [[ -n "$plan" ]] || return 1
    journals=$(registry_journals) || return 1
    IFS=$'\t' read -r seq latest <<< "${journals##*$'\n'}"
    (( seq < 999999999 )) || return 1
    if grep -q $'\tbat\t' <<< "$plan"; then bat_changed=1; uninstall_bat_preflight || return 1; fi
    if [[ "$execution_mode" == apply ]]; then
        printf '%s\n' "$plan"
        confirm 'Restore this uninstall snapshot?' || return 1
        [[ $(undo_uninstall_plan "$id") == "$plan" ]] || return 1
    fi
    GRAPHITE_DRY_RUN=0
    backup_begin || return 1
    snapshot=$GRAPHITE_BACKUP_DIR
    undo_rollback() {
        local rc=$?
        trap - EXIT INT TERM
        if [[ $(cat "$snapshot/transaction.status" 2>/dev/null) == completed ]]; then exit "$rc"; fi
        case "$state" in
            preparing) transaction_status aborted || :;;
            deploying) if cache_restore && backup_restore; then transaction_status rolled-back || exit 1; else transaction_status rollback-failed || :; fi;;
        esac
        exit "$rc"
    }
    trap undo_rollback EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    transaction_status preparing || return 1
    printf '%s\n' "$id" > "$snapshot/undo-uninstall.source" || return 1
    printf '%s\n' "$((seq+1))" > "$snapshot/registry.sequence" || return 1
    printf '%s\n' "$plan" > "$snapshot/registry.tsv" || return 1
    while IFS=$'\t' read -r mod comp dst kind orig hash mode; do
        backup_capture "$dst" || return 1
    done <<< "$plan"
    [[ $(undo_uninstall_plan "$id") == "$plan" ]] || return 1
    transaction_status deploying || return 1
    state=deploying
    while IFS=$'\t' read -r mod comp dst kind orig hash mode; do
        (backup_open "$id" && backup_restore "$dst") || return 1
        uninstall_check_current "$dst" "$hash" "$mode" || return 1
    done <<< "$plan"
    if (( bat_changed )); then uninstall_bat_rebuild || return 1; fi
    transaction_status completed || return 1
    state=completed
    log_success "${execution_mode^} uninstall undo completed: ${snapshot##*/}"
)
