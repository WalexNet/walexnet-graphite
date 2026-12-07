#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Read-only uninstall planning. No writes to HOME or snapshots.
uninstall_plan() (
    local selected="$1" bat_enabled="${2:-0}" index mod component dst kind original hash mode first last action actual src parent
    local -A allowed=()
    local bat_blocked=0 rows='' line
    local m c cmds s d permissions state extra
    while IFS=$'\t' read -r m c cmds s d permissions state extra; do
        [[ "$state" == ready ]] || continue
        allowed[$d]="$m:$c"
    done < "$GRAPHITE_ROOT/configs/manifest.tsv"
    for d in LICENSE transient-prompt.zsh-theme; do
        allowed[.config/zsh/zsh-transient-prompt/$d]=terminal:zsh
    done
    index=$(registry_index) || return 1
    printf 'MODULE\tCOMPONENT\tACTION\tDESTINATION\tORIGINAL_SNAPSHOT\n'
    [[ -n "$index" ]] || return 0
    while IFS=$'\t' read -r mod component dst kind original hash mode first last; do
        [[ ",$selected," == *",$mod,"* ]] || continue
        action=keep-conflict
        if [[ ${allowed[$dst]:-} == "$mod:$component" ]] && backup_check_path "$dst" >&2 &&
            [[ ! -L "$HOME/$dst" && ( ! -e "$HOME/$dst" || -f "$HOME/$dst" ) ]]; then
            if [[ ! -e "$HOME/$dst" ]]; then action=keep-missing
            elif [[ ! -O "$HOME/$dst" ]]; then action=keep-conflict
            else
                actual=$(sha256sum < "$HOME/$dst") || return 1
                if [[ ${actual%% *} != "$hash" || $(stat -c %a -- "$HOME/$dst") != "$mode" ]]; then action=keep-modified
                elif [[ "$kind" == absent ]]; then action=remove
                elif [[ "$kind" == file ]]; then
                    backup_open "$first" || return 1
                    src="$GRAPHITE_BACKUP_DIR/files/$dst"
                    parent=${src%/*}
                    if backup_safe_directory_path "$parent" >&2 && [[ -f "$src" && ! -L "$src" && -O "$src" && $(stat -c %a -- "$src") == "$original" ]]; then
                        action=restore
                    else action=keep-invalid-original; fi
                fi
                if [[ "$component" == bat && ( "$action" == restore || "$action" == remove ) && "$bat_enabled" != 1 ]]; then action=defer-bat-cache; fi
            fi
        fi
        if [[ "$component" == bat && "$action" != restore && "$action" != remove ]]; then bat_blocked=1; fi
        line=$(printf '%s\t%s\t%s\t%s\t%s' "$mod" "$component" "$action" "$dst" "$first")
        rows+="$line"$'\n'
    done <<< "$index"
    [[ -n "$rows" ]] || return 0
    if (( bat_blocked )); then
        awk -F '\t' 'BEGIN {OFS=FS} $2=="bat" && ($3=="restore" || $3=="remove") {$3="defer-bat-cache"} NF {print}' <<< "$rows"
    else printf '%s' "$rows"; fi
)

# Apply requires a terminal and the same HOME-relative layout as installation.
uninstall_execution_guard() {
    case "$1" in
        sandbox)
    [[ -n ${GRAPHITE_SANDBOX:-} && "$GRAPHITE_SANDBOX" == /tmp/* && -d "$GRAPHITE_SANDBOX" && ! -L "$GRAPHITE_SANDBOX" &&
       "$HOME" == "$GRAPHITE_SANDBOX/home" && ${XDG_STATE_HOME:-} == "$GRAPHITE_SANDBOX/state" ]] || { log_error 'Sandbox required.'; return 1; }
            ;;
        apply)
            [[ -z ${GRAPHITE_SANDBOX:-} && -t 0 && -t 1 ]] || { log_error 'Apply requires an interactive terminal outside sandbox mode.'; return 1; }
            [[ ${XDG_CONFIG_HOME:-$HOME/.config} == "$HOME/.config" &&
               ${XDG_DATA_HOME:-$HOME/.local/share} == "$HOME/.local/share" &&
               ${ZDOTDIR:-$HOME} == "$HOME" ]] || { log_error 'Unsupported custom configuration paths.'; return 1; }
            ;;
        *) return 1;;
    esac
}

# Transactional uninstall.
uninstall_run() (
    local execution_mode=${3:-sandbox}
    local selected="$1" plan index mod component action dst first kind original hash mode last row
    local snapshot state=preparing journals n id seq=0 tmp bat_enabled="${2:-0}" bat_changed=0
    local -a paths=() actions=() originals=() hashes=() modes=() modules=() components=()
    require_non_root
    uninstall_execution_guard "$execution_mode" || return 1
    backup_lock || return 1
    transaction_check_pending || return 1
    plan=$(uninstall_plan "$selected" "$bat_enabled") || return 1
    if [[ "$execution_mode" == apply ]]; then
        printf '%s\n' "$plan"
        if awk -F '\t' 'NR>1 && $3!="restore" && $3!="remove" {bad=1} END {exit !bad}' <<< "$plan"; then
            log_error 'Selected modules contain protected files; no changes made.'; return 1
        fi
    fi
    index=$(registry_index) || return 1
    while IFS=$'\t' read -r mod component action dst first; do
        case "$action" in restore|remove) ;; *) continue;; esac
        row=$(awk -F '\t' -v p="$dst" '$3==p' <<< "$index") || return 1
        IFS=$'\t' read -r mod component dst kind original hash mode first last <<< "$row"
        if [[ "$component" == bat ]]; then bat_changed=1; fi
        paths+=("$dst"); actions+=("$action"); originals+=("$first"); hashes+=("$hash"); modes+=("$mode"); modules+=("$mod"); components+=("$component")
    done <<< "$plan"
    (( ${#paths[@]} )) || { log_info 'No eligible files to uninstall.'; return 0; }
    if (( bat_changed )); then
        uninstall_bat_preflight || return 1
    fi
    if [[ "$execution_mode" == apply ]]; then
        confirm 'Apply this uninstall plan?' || return 1
        [[ $(uninstall_plan "$selected" "$bat_enabled") == "$plan" ]] || return 1
    fi
    journals=$(registry_journals) || return 1
    if [[ -n "$journals" ]]; then while IFS=$'\t' read -r n id; do seq=$n; done <<< "$journals"; fi
    (( seq < 999999999 )) || return 1
    GRAPHITE_DRY_RUN=0
    backup_begin || return 1
    snapshot=$GRAPHITE_BACKUP_DIR
    uninstall_rollback() {
        local rc=$?
        trap - EXIT INT TERM
        # The completed marker is the commit point, even if a signal arrives
        # between publishing it and updating the shell-local state.
        if [[ $(cat "$snapshot/transaction.status" 2>/dev/null) == completed ]]; then exit "$rc"; fi
        case "$state" in
            preparing) transaction_status aborted || : ;;
            deploying)
                log_error "Uninstall failed; restoring ${snapshot##*/}"
                if cache_restore && backup_restore; then transaction_status rolled-back || exit 1
                else transaction_status rollback-failed || :; fi ;;
        esac
        exit "$rc"
    }
    trap uninstall_rollback EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    transaction_status preparing || return 1
    printf 'uninstall\n' > "$snapshot/uninstall.kind" || return 1
    printf '%s\n' "$((seq+1))" > "$snapshot/registry.sequence" || return 1
    : > "$snapshot/registry.tsv" || return 1
    local i
    for i in "${!paths[@]}"; do
        dst=${paths[i]}
        uninstall_check_current "$dst" "${hashes[i]}" "${modes[i]}" || return 1
        backup_capture "$dst" || return 1
        printf '%s\t%s\t%s\tremoved\t-\t%s\t%s\n' "${modules[i]}" "${components[i]}" "$dst" "${hashes[i]}" "${modes[i]}" >> "$snapshot/registry.tsv" || return 1
    done
    transaction_status deploying || return 1
    state=deploying
    for i in "${!paths[@]}"; do
        dst=${paths[i]}
        uninstall_check_current "$dst" "${hashes[i]}" "${modes[i]}" || return 1
        if [[ ${actions[i]} == restore ]]; then
            # Restore only this path from its first snapshot, in a subshell.
            (backup_open "${originals[i]}" && backup_restore "$dst") || return 1
        else
            rm -- "$HOME/$dst" || return 1
        fi
        log_success "Uninstalled: $dst"
    done
    if (( bat_changed )); then uninstall_bat_rebuild || return 1; fi
    transaction_status completed || return 1
    state=completed
    log_success "${execution_mode^} uninstall completed: ${snapshot##*/}"
)

uninstall_check_current() {
    local dst=$1 hash=$2 mode=$3 actual
    backup_check_path "$dst" || return 1
    [[ -f "$HOME/$dst" && ! -L "$HOME/$dst" && -O "$HOME/$dst" && $(stat -c %a -- "$HOME/$dst") == "$mode" ]] || return 1
    actual=$(sha256sum < "$HOME/$dst") || return 1
    [[ ${actual%% *} == "$hash" ]]
}

# Rebuild from remaining personal themes/syntaxes, not a stale historical cache.
uninstall_bat_preflight() {
    [[ ${XDG_CONFIG_HOME:-$HOME/.config} == "$HOME/.config" ]] || return 1
    backup_safe_directory_path "$HOME/.config/bat" || return 1
    cache_target >/dev/null || return 1
    command -v bat >/dev/null 2>&1 || command -v batcat >/dev/null 2>&1
}

uninstall_bat_rebuild() {
    local cmd stage published file
    uninstall_bat_preflight || return 1
    if command -v bat >/dev/null 2>&1; then cmd=bat; else cmd=batcat; fi
    stage=$(mktemp -d -- "$GRAPHITE_BACKUP_DIR/bat-uninstall-XXXXXX") || return 1
    env -u BAT_THEME BAT_CACHE_PATH="$stage" BAT_CONFIG_DIR="$HOME/.config/bat" \
        BAT_CONFIG_PATH=/dev/null "$cmd" cache --build || return 1
    env -u BAT_THEME BAT_CACHE_PATH="$stage" BAT_CONFIG_DIR="$HOME/.config/bat" \
        BAT_CONFIG_PATH=/dev/null "$cmd" --list-themes >/dev/null || return 1
    cache_prepare_publish "$stage" || return 1
    published=$(cache_target) || return 1
    for file in "$stage"/*; do
        [[ -f "$published/${file##*/}" && ! -L "$published/${file##*/}" ]] &&
            cmp -s -- "$file" "$published/${file##*/}" || return 1
    done
    env -u BAT_THEME BAT_CACHE_PATH="$published" BAT_CONFIG_DIR="$HOME/.config/bat" \
        BAT_CONFIG_PATH=/dev/null "$cmd" --list-themes >/dev/null || return 1
    log_success 'Bat cache rebuilt from remaining configurations.'
}
