#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Experimental: only called from isolated test runner, not install.sh.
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

transaction_run() (
    local selected="$1" plan component src dst cache cmd snapshot status
    local active=0
    # This prototype intentionally requires an isolated HOME and state directory.
    [[ -n ${GRAPHITE_SANDBOX:-} && -d "$GRAPHITE_SANDBOX" && ! -L "$GRAPHITE_SANDBOX" &&
       "$HOME" == "$GRAPHITE_SANDBOX/home" && "$XDG_STATE_HOME" == "$GRAPHITE_SANDBOX/state" &&
       "$GRAPHITE_SANDBOX" == /tmp/* ]] || { log_error 'Sandbox required.'; return 1; }
    [[ ! -L "$XDG_STATE_HOME" && ! -L "$XDG_STATE_HOME/walexnet-graphite" && ! -L "$XDG_STATE_HOME/walexnet-graphite/backups" ]] || return 1
    preflight_configs "$selected" || return 1
    plan=$(transaction_plan "$selected") || return 1
    [[ -n "$plan" ]] || { log_info 'No candidate files.'; return 0; }
    while IFS=$'\t' read -r component src dst; do
        GRAPHITE_DRY_RUN=1 config_install_file "$src" "$dst" 644 || return 1
    done <<< "$plan"
    GRAPHITE_DRY_RUN=0
    backup_begin || return 1
    snapshot="$GRAPHITE_BACKUP_DIR"
    status="$snapshot/transaction.status"
    printf 'preparing\n' > "$status" || return 1
    # Capture every target before the first write. The snapshot is retained.
    while IFS=$'\t' read -r component src dst; do
        backup_capture "$dst" || return 1
    done <<< "$plan"
    rollback() {
        local rc=$?
        trap - EXIT INT TERM
        if (( active )); then
            log_error "Transaction failed; restoring ${snapshot##*/}"
            if backup_restore; then
                printf 'rolled-back\n' > "$status"
                log_info 'Rollback completed.'
            else
                printf 'rollback-failed\n' > "$status"
                log_error "Manual recovery required: ${snapshot##*/}"
            fi
            [[ -z ${cache:-} ]] || rm -rf -- "$cache"
            (( rc != 0 )) || rc=1
        fi
        exit "$rc"
    }
    trap rollback EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    active=1
    printf 'deploying\n' > "$status" || return 1
    while IFS=$'\t' read -r component src dst; do
        config_install_file "$src" "$dst" 644 || return 1
    done <<< "$plan"
    if grep -q $'^bat\t' <<< "$plan"; then
        cmd=$(actions_bat_command) || return 1
        cache=$(mktemp -d -- "$snapshot/bat-cache-XXXXXX") || return 1
        env -u BAT_THEME BAT_CACHE_PATH="$cache" BAT_CONFIG_DIR="$HOME/.config/bat" \
            BAT_CONFIG_PATH="$HOME/.config/bat/config" "$cmd" cache --build || return 1
    fi
    printf 'completed\n' > "$status" || return 1
    active=0
    log_success "Sandbox transaction completed: ${snapshot##*/}"
)
