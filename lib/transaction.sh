#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Shared transaction engine; cache journal is also used during recovery.
source "$(dirname -- "${BASH_SOURCE[0]}")/cache.sh"
source "$(dirname -- "${BASH_SOURCE[0]}")/registry.sh"
transaction_plan() {
    local selected="$1" plan state mod component src dst
    local -A seen=()
    plan=$(manifest_plan "$selected") || return 1
    while IFS=$'\t' read -r state mod component src dst; do
        [[ "$state" == candidate ]] || continue
        [[ ! ${seen[$dst]+x} ]] || return 1
        seen[$dst]=1
        printf '%s\t%s\t%s\n' "$component" "$src" "$dst"
    done <<< "$plan"
    if grep -q $'^candidate\tterminal\tzsh\t' <<< "$plan"; then
        actions_verify_vendor >&2 || return 1
        for src in LICENSE transient-prompt.zsh-theme; do
            dst=".config/zsh/zsh-transient-prompt/$src"
            [[ ! ${seen[$dst]+x} ]] || return 1
            printf 'zsh\tvendor/zsh-transient-prompt/%s\t%s\n' "$src" "$dst"
        done
    fi
}

# Atomic status replacement (not a power-loss durability guarantee).
transaction_status() {
    local status="$1" tmp
    tmp=$(mktemp -- "$GRAPHITE_BACKUP_DIR/.status-XXXXXX") || return 1
    if ! printf '%s\n' "$status" > "$tmp" || ! mv -Tf -- "$tmp" "$GRAPHITE_BACKUP_DIR/transaction.status"; then
        rm -f -- "$tmp"; return 1
    fi
}

transaction_check_pending() {
    local file status
    for file in "$GRAPHITE_BACKUP_ROOT"/*/transaction.status; do
        [[ -e "$file" || -L "$file" ]] || continue
        [[ -f "$file" && ! -L "$file" && ! -L "${file%/*}" ]] || return 1
        status=$(cat -- "$file") || return 1
        case "$status" in
            completed|rolled-back|aborted|recovered) ;;
            *) log_error "Unresolved transaction: $(basename -- "${file%/*}") ($status)."; return 1 ;;
        esac
    done
}

# Record directories absent before the first write. Only ancestors of planned
# targets are recorded. Recovery removes them with rmdir, never rm -rf.
transaction_record_dirs() {
    local plan="$1" component src dst parent
    local -A seen=()
    local file="$GRAPHITE_BACKUP_DIR/created-dirs"
    : > "$file" || return 1
    while IFS=$'\t' read -r component src dst; do
        backup_check_path "$dst" || return 1
        parent="$dst"
        while [[ "$parent" == */* ]]; do
            parent=${parent%/*}
            if [[ ! -e "$HOME/$parent" && ! -L "$HOME/$parent" && ! ${seen[$parent]+x} ]]; then
                seen[$parent]=1
                printf '%s\n' "$parent" >> "$file" || return 1
            fi
        done
    done <<< "$plan"
}

transaction_cleanup_dirs() {
    local dir kind rel found list
    local file="$GRAPHITE_BACKUP_DIR/created-dirs"
    [[ -e "$file" || -L "$file" ]] || return 0 # Older sandbox snapshots.
    [[ -f "$file" && ! -L "$file" ]] || return 1
    list=$(LC_ALL=C sort -ru -- "$file") || return 1
    [[ -n "$list" ]] || return 0
    # Validate all recorded names against snapshot destinations before removal.
    while IFS= read -r dir; do
        found=0
        while IFS=$'\t' read -r kind rel; do
            if [[ "$rel" == "$dir/"* ]]; then
                backup_check_path "$rel" || return 1
                found=1; break
            fi
        done < "$GRAPHITE_BACKUP_DIR/manifest.tsv"
        (( found )) || return 1
    done <<< "$list"
    while IFS= read -r dir; do
        [[ ! -L "$HOME/$dir" ]] || return 1
        [[ -d "$HOME/$dir" ]] || continue
        rmdir -- "$HOME/$dir" 2>/dev/null || log_warning "Keeping directory: $dir (not empty or not removable)."
    done <<< "$list"
}

# Called only while the Graphite lock is held, after the explicit recovery plan.
transaction_recover() {
    local state
    [[ -f "$GRAPHITE_BACKUP_DIR/transaction.status" && ! -L "$GRAPHITE_BACKUP_DIR/transaction.status" ]] || return 1
    grep -Fxq "home=$HOME" "$GRAPHITE_BACKUP_DIR/metadata.conf" || {
        log_error 'Recovery requires a snapshot explicitly bound to this HOME.'; return 1;
    }
    state=$(cat -- "$GRAPHITE_BACKUP_DIR/transaction.status") || return 1
    case "$state" in
        preparing)
            log_info 'Preparation was interrupted before any configuration writes.'
            [[ "$GRAPHITE_DRY_RUN" == 1 ]] || transaction_status aborted ;;
        deploying|rollback-failed)
            cache_restore || return 1
            backup_restore || return 1
            if [[ "$GRAPHITE_DRY_RUN" == 0 ]]; then
                transaction_cleanup_dirs || return 1
                transaction_status recovered || return 1
            fi ;;
        *) log_error "Snapshot is not recoverable in state: $state"; return 1 ;;
    esac
}

transaction_run() (
    local selected="$1" plan changed='' component src dst cache='' cmd snapshot state='preparing' source_path mode
    local execution_mode=${2:-sandbox}
    case "$execution_mode" in
        sandbox)
            [[ -n ${GRAPHITE_SANDBOX:-} && -d "$GRAPHITE_SANDBOX" && ! -L "$GRAPHITE_SANDBOX" &&
               "$HOME" == "$GRAPHITE_SANDBOX/home" && "$XDG_STATE_HOME" == "$GRAPHITE_SANDBOX/state" &&
               "$GRAPHITE_SANDBOX" == /tmp/* ]] || { log_error 'Sandbox required.'; return 1; } ;;
        apply)
            require_non_root
            [[ -z ${GRAPHITE_SANDBOX:-} ]] || { log_error 'Unexpected sandbox environment.'; return 1; } ;;
        *) return 1 ;;
    esac
    preflight_configs "$selected" || return 1
    plan=$(transaction_plan "$selected") || return 1
    [[ -n "$plan" ]] || { log_info 'No candidate files.'; return 0; }
    backup_lock || return 1
    transaction_check_pending || return 1
    # Validate under the lock, and retain only entries whose bytes or mode differ.
    while IFS=$'\t' read -r component src dst; do
        GRAPHITE_DRY_RUN=1 config_install_file "$src" "$dst" 644 || return 1
        case "$src" in vendor/zsh-transient-prompt/*) source_path="$GRAPHITE_ROOT/$src" ;; *) source_path="$GRAPHITE_ROOT/configs/$src" ;; esac
        if [[ -f "$HOME/$dst" && ! -L "$HOME/$dst" ]] &&
           cmp -s -- "$source_path" "$HOME/$dst" && [[ $(stat -c '%a' -- "$HOME/$dst") == 644 ]]; then
            continue
        fi
        printf -v changed '%s%s\t%s\t%s\n' "$changed" "$component" "$src" "$dst"
    done <<< "$plan"
    [[ -n "$changed" ]] || { log_success 'No changes required; no snapshot created.'; return 0; }
    changed=${changed%$'\n'}
    if grep -q $'^bat\t' <<< "$changed"; then
        cache_target >/dev/null || return 1
    fi
    GRAPHITE_DRY_RUN=0
    backup_begin || return 1
    snapshot="$GRAPHITE_BACKUP_DIR"
    rollback() {
        local rc=$?
        trap - EXIT INT TERM
        case "$state" in
            preparing)
                transaction_status aborted || log_error "Cannot mark aborted snapshot: ${snapshot##*/}"
                (( rc != 0 )) || rc=1 ;;
            deploying)
                log_error "Transaction failed; restoring ${snapshot##*/}"
                if cache_restore && backup_restore && transaction_cleanup_dirs; then
                    transaction_status rolled-back || { log_error 'Cannot record rollback status.'; exit 1; }
                    log_info 'Rollback completed.'
                else
                    transaction_status rollback-failed || :
                    log_error "Manual recovery required: ${snapshot##*/}"
                fi
                [[ -z "$cache" ]] || rm -rf -- "$cache"
                (( rc != 0 )) || rc=1 ;;
        esac
        exit "$rc"
    }
    trap rollback EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    transaction_status preparing || return 1
    while IFS=$'\t' read -r component src dst; do
        backup_capture "$dst" || return 1
    done <<< "$changed"
    transaction_record_dirs "$changed" || return 1
    transaction_status deploying || return 1
    state=deploying
    while IFS=$'\t' read -r component src dst; do
        config_install_file "$src" "$dst" 644 || return 1
    done <<< "$changed"
    if grep -q $'^bat\t' <<< "$changed"; then
        cmd=$(actions_bat_command) || return 1
        cache=$(mktemp -d -- "$snapshot/bat-cache-XXXXXX") || return 1
        env -u BAT_THEME BAT_CACHE_PATH="$cache" BAT_CONFIG_DIR="$HOME/.config/bat" \
            BAT_CONFIG_PATH="$HOME/.config/bat/config" "$cmd" cache --build || return 1
        env -u BAT_THEME BAT_CACHE_PATH="$cache" BAT_CONFIG_DIR="$HOME/.config/bat" \
            BAT_CONFIG_PATH="$HOME/.config/bat/config" "$cmd" --list-themes | grep -Fx walexnet-graphite >/dev/null || return 1
        cache_prepare_publish "$cache" || return 1
        local published file
        published=$(cache_target) || return 1
        for file in "$cache"/*; do
            [[ -f "$published/${file##*/}" && ! -L "$published/${file##*/}" ]] &&
                cmp -s -- "$file" "$published/${file##*/}" || return 1
            log_success "Published Bat cache: $published/${file##*/}"
        done
        env -u BAT_THEME BAT_CACHE_PATH="$published" BAT_CONFIG_DIR="$HOME/.config/bat" \
            BAT_CONFIG_PATH="$HOME/.config/bat/config" "$cmd" --list-themes | grep -Fx walexnet-graphite >/dev/null || return 1
    fi
    registry_record "$changed" || return 1
    transaction_status completed || return 1
    state=completed
    log_success "${execution_mode^} transaction completed: ${snapshot##*/}"
)
