#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Login shell is a separate, explicitly authorized operation.
shell_current() {
    local entry name password uid gid gecos home shell
    entry=$(getent passwd "$UID") || return 1
    IFS=: read -r name password uid gid gecos home shell <<< "$entry"
    [[ "$uid" == "$UID" && "$home" == "$HOME" && "$shell" == /* && "$shell" != *[[:space:]]* ]] || return 1
    printf '%s\n' "$shell"
}
shell_target() {
    local target
    target=$(type -P zsh) || return 1
    [[ "$target" == /* && -x "$target" ]] && grep -Fxq -- "$target" /etc/shells || return 1
    printf '%s\n' "$target"
}
shell_record_read() {
    local record="$GRAPHITE_BACKUP_ROOT/.login-shell" extra
    [[ -f "$record" && ! -L "$record" && -O "$record" && $(stat -c '%a' "$record") == 600 ]] || return 1
    IFS=$'\t' read -r SHELL_OLD SHELL_NEW extra < "$record" || return 1
    [[ -z "$extra" && "$SHELL_OLD" == /* && "$SHELL_NEW" == /* && "$SHELL_OLD" != *[[:space:]]* && "$SHELL_NEW" != *[[:space:]]* ]] || return 1
    [[ $(wc -l < "$record") == 1 ]]
}
shell_status() (
    backup_init_state || return 1
    local record="$GRAPHITE_BACKUP_ROOT/.login-shell"
    [[ -e "$record" || -L "$record" ]] || return 0
    shell_record_read || return 1
    local current
    current=$(shell_current) || return 1
    printf 'Login shell: original=%s managed=%s current=%s\n' "$SHELL_OLD" "$SHELL_NEW" "$current"
)
shell_install() (
    require_non_root
    backup_lock || return 1
    transaction_check_pending || return 1
    local current target record tmp
    current=$(shell_current) || return 1
    target=$(shell_target) || return 1
    record="$GRAPHITE_BACKUP_ROOT/.login-shell"
    if [[ -e "$record" || -L "$record" ]]; then
        shell_record_read || return 1
        [[ "$target" == "$SHELL_NEW" && ( "$current" == "$SHELL_OLD" || "$current" == "$SHELL_NEW" ) ]] || return 1
    elif [[ "$current" != "$target" ]]; then
        [[ -x "$current" ]] && grep -Fxq -- "$current" /etc/shells || return 1
        tmp=$(mktemp "$GRAPHITE_BACKUP_ROOT/.shell-XXXXXX") || return 1
        if ! printf '%s\t%s\n' "$current" "$target" > "$tmp" || ! ln -T -- "$tmp" "$record"; then rm -f -- "$tmp"; return 1; fi
        rm -- "$tmp" || return 1
    fi
    if [[ "$current" != "$target" ]]; then
        chsh -s "$target" || return 1
        [[ $(shell_current) == "$target" ]] || return 1
    fi
    log_success "Login shell: $target (effective at next login)."
)
shell_remove() (
    require_non_root
    backup_lock || return 1
    transaction_check_pending || return 1
    local record="$GRAPHITE_BACKUP_ROOT/.login-shell" current
    [[ -e "$record" || -L "$record" ]] || return 0
    shell_record_read || return 1
    current=$(shell_current) || return 1
    if [[ "$current" == "$SHELL_NEW" ]]; then
        [[ -x "$SHELL_OLD" ]] && grep -Fxq -- "$SHELL_OLD" /etc/shells || return 1
        chsh -s "$SHELL_OLD" || return 1
        [[ $(shell_current) == "$SHELL_OLD" ]] || return 1
    elif [[ "$current" != "$SHELL_OLD" ]]; then
        log_error 'Login shell changed outside Graphite; preserving it.'; return 1
    fi
    rm -- "$record" || return 1
    log_success 'Original login shell retained or restored.'
)
