#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Read-only command normalization planner. No HOME writes.
compatibility_plan() {
    local name alternative destination native target
    [[ "$HOME" == /* && -d "$HOME" && -O "$HOME" ]] || return 1
    backup_safe_directory_path "$HOME/.local/bin" || return 1
    for name in bat fd; do
        case "$name" in bat) alternative=batcat ;; fd) alternative=fdfind ;; esac
        destination="$HOME/.local/bin/$name"
        native=$(type -P "$name" || :)
        target=$(type -P "$alternative" || :)
        if [[ -e "$destination" || -L "$destination" ]]; then
            printf '%s\t%s\t%s\n' "$name" preserve "$destination"
        elif [[ -n "$native" && -f "$native" && -x "$native" ]]; then
            printf '%s\t%s\t%s\n' "$name" native "$native"
        elif [[ "$target" == /* && -f "$target" && -x "$target" ]]; then
            printf '%s\t%s\t%s\n' "$name" link "$target"
        else
            printf '%s\t%s\t%s\n' "$name" missing -
        fi
    done
}

# A private directory on the same filesystem as the command links retains
# a hard link to each symlink inode. Never infer ownership from target text.
# An interrupted operation leaves a marker that can be retried or removed.
compatibility_paths() {
    local dir="$HOME/.local/bin"
    backup_safe_directory_path "$dir" || return 1
    [[ -d "$HOME" && -O "$HOME" ]] || return 1
    local parent
    for parent in "$HOME/.local" "$dir"; do
        [[ ! -e "$parent" || -O "$parent" ]] || return 1
    done
    COMPATIBILITY_DIR="$dir/.walexnet-graphite-links"
    backup_safe_directory_path "$COMPATIBILITY_DIR" || return 1
    if [[ -d "$COMPATIBILITY_DIR" ]]; then
        [[ -O "$COMPATIBILITY_DIR" && $(stat -c '%a' -- "$COMPATIBILITY_DIR") == 700 ]] || return 1
    fi
}

compatibility_marker_valid() {
    [[ -L "$1" && $(stat -c '%u' -- "$1") == "$UID" ]] || return 1
    local target
    target=$(readlink -- "$1") || return 1
    [[ "$target" == /* && "$target" != *$'\n'* && "$target" != *$'\t'* ]]
}

compatibility_owned() {
    compatibility_marker_valid "$1" && [[ -L "$2" ]] &&
        [[ $(stat -c '%d:%i' -- "$1") == "$(stat -c '%d:%i' -- "$2")" ]]
}

# Read-only report, including ownership and interrupted operations.
compatibility_status() (
    compatibility_paths || return 1
    local name marker dest
    for name in bat fd; do
        marker="$COMPATIBILITY_DIR/$name"; dest="$HOME/.local/bin/$name"
        [[ -e "$marker" || -L "$marker" ]] || continue
        compatibility_marker_valid "$marker" || return 1
        if compatibility_owned "$marker" "$dest"; then
            printf '%s\tmanaged\t%s\n' "$name" "$dest"
        elif [[ -e "$dest" || -L "$dest" ]]; then
            printf '%s\tconflict\t%s\n' "$name" "$dest"
        else
            printf '%s\tpending-or-missing\t%s\n' "$name" "$dest"
        fi
    done
)

# Called only after explicit user confirmation. Uses the existing advisory
# lock, but is a separate operation from configuration transactions.
compatibility_apply() (
    local plan name action target marker dest
    compatibility_paths || return 1
    plan=$(compatibility_plan) || return 1
    backup_lock || return 1
    transaction_check_pending || return 1
    compatibility_paths || return 1
    plan=$(compatibility_plan) || return 1
    while IFS=$'\t' read -r name action target; do
        case "$name" in bat|fd) ;; *) return 1;; esac
        marker="$COMPATIBILITY_DIR/$name"; dest="$HOME/.local/bin/$name"
        case "$action" in
            native) log_info "Native command retained: $name"; continue ;;
            preserve)
                if compatibility_owned "$marker" "$dest"; then
                    [[ -x "$dest" ]] || { log_error "Managed command is broken: $dest"; return 1; }
                    log_info "Managed command retained: $name"
                else
                    log_warning "Existing user path preserved: $dest"
                fi
                continue ;;
            missing) log_warning "Optional command unavailable: $name"; continue ;;
            link) ;;
            *) return 1 ;;
        esac
        [[ "$target" == /* && "$target" != *$'\n'* && "$target" != *$'\t'* && -f "$target" && -x "$target" ]] || return 1
        (umask 077; mkdir -p -- "$COMPATIBILITY_DIR") || return 1
        compatibility_paths || return 1
        if [[ -e "$marker" || -L "$marker" ]]; then
            compatibility_marker_valid "$marker" && [[ $(readlink -- "$marker") == "$target" ]] || return 1
        else
            ln -sT -- "$target" "$marker" || return 1
        fi
        # GNU ln -P links the symlink itself, not the executable it targets.
        # No -f: a concurrent or existing destination is never replaced.
        ln -PT -- "$marker" "$dest" || return 1
        compatibility_owned "$marker" "$dest" && [[ -x "$dest" ]] || return 1
        log_success "Compatibility command installed: $name -> $target"
    done <<< "$plan"
)

compatibility_remove() (
    local name marker dest
    compatibility_paths || return 1
    [[ -d "$COMPATIBILITY_DIR" ]] || return 0
    backup_lock || return 1
    transaction_check_pending || return 1
    compatibility_paths || return 1
    # Validate all records before making changes.
    for name in bat fd; do
        marker="$COMPATIBILITY_DIR/$name"; dest="$HOME/.local/bin/$name"
        [[ -e "$marker" || -L "$marker" ]] || continue
        compatibility_marker_valid "$marker" || return 1
        if [[ -e "$dest" || -L "$dest" ]] && ! compatibility_owned "$marker" "$dest"; then
            log_error "Compatibility destination changed; preserving it: $dest"
            return 1
        fi
    done
    for name in bat fd; do
        marker="$COMPATIBILITY_DIR/$name"; dest="$HOME/.local/bin/$name"
        [[ -L "$marker" ]] || continue
        if [[ -e "$dest" || -L "$dest" ]]; then
            compatibility_owned "$marker" "$dest" || return 1
            rm -- "$dest" || return 1
        fi
        rm -- "$marker" || return 1
        log_success "Compatibility record removed: $name"
    done
    rmdir -- "$COMPATIBILITY_DIR" 2>/dev/null || :
)
