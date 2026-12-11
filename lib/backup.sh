#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite - user configuration snapshots

# Only explicitly supported user configuration paths are accepted.
backup_path_allowed() {
    case "$1" in
        .zshrc|.vimrc|.config/starship.toml|.config/starship-graphite-server.toml|.config/starship-graphite-lightweight.toml|\
        .config/zsh/*|.config/micro/*|.config/fastfetch/*|\
        .config/kitty/*|.vim/colors/*|.config/geany/*|\
        .config/conky/*|.lazarus/*|\
        .config/bat/config|.config/bat/themes/walexnet-graphite.tmTheme|\
        .local/share/xfce4/terminal/colorschemes/walexnet-graphite.theme|\
        .local/share/org.kde.syntax-highlighting/themes/walexnet-graphite.theme) ;;
        *) return 1 ;;
    esac
    [[ "$1" =~ ^[a-zA-Z0-9._/-]+$ && "$1" != */ &&
       "/$1/" != *'/../'* && "/$1/" != *'/./'* && "$1" != *//* ]]
}

# Reject symlinked ancestors: never traverse a link outside HOME.
backup_check_path() {
    local rel="$1" parent
    backup_path_allowed "$rel" || { log_error "Unsupported path: $rel"; return 1; }
    parent="${rel%/*}"
    [[ "$parent" != "$rel" ]] || return 0
    while :; do
        if [[ -L "$HOME/$parent" || ( -e "$HOME/$parent" && ! -d "$HOME/$parent" ) ]]; then
            log_error "Unsafe parent: $HOME/$parent"; return 1
        fi
        [[ "$parent" == */* ]] || break
        parent="${parent%/*}"
    done
}

# Require a normalized absolute directory path with no symlink ancestors.
backup_safe_directory_path() {
    local path="$1" part current=''
    local -a parts=()
    [[ "$path" == /* && "$path" != / && "$path" != */ &&
       "$path" != *$'\n'* && "$path" != *$'\t'* &&
       "$path" != *//* && "/$path/" != *'/../'* && "/$path/" != *'/./'* ]] || return 1
    IFS=/ read -r -a parts <<< "${path#/}"
    for part in "${parts[@]}"; do
        current="$current/$part"
        [[ ! -L "$current" && ( ! -e "$current" || -d "$current" ) ]] || {
            log_error "Unsafe state or HOME directory: $current"; return 1;
        }
    done
}

backup_init_state() {
    GRAPHITE_BACKUP_ROOT="${XDG_STATE_HOME:-$HOME/.local/state}/walexnet-graphite/backups"
    backup_safe_directory_path "$HOME" && [[ -d "$HOME" && -O "$HOME" ]] || {
        log_error 'HOME must be a real directory owned by the current user.'; return 1;
    }
    backup_safe_directory_path "$GRAPHITE_BACKUP_ROOT" || return 1
    if [[ -d "$GRAPHITE_BACKUP_ROOT" ]]; then
        local mode
        mode=$(stat -c '%a' -- "$GRAPHITE_BACKUP_ROOT") || return 1
        [[ -O "$GRAPHITE_BACKUP_ROOT" && "$mode" == 700 ]] || {
            log_error 'Backup directory must be owned by the user and have mode 700.'; return 1;
        }
    fi
    return 0
}

# Advisory lock on the directory itself; no lock-file symlink is followed.
# Call from a subshell or a dedicated script, so exit releases the descriptor.
backup_lock() {
    backup_init_state || return 1
    command -v flock >/dev/null 2>&1 || { log_error 'flock is required.'; return 1; }
    (umask 077; mkdir -p -- "$GRAPHITE_BACKUP_ROOT") || return 1
    backup_init_state || return 1
    exec {GRAPHITE_BACKUP_LOCK_FD}< "$GRAPHITE_BACKUP_ROOT" || return 1
    if ! flock -n "$GRAPHITE_BACKUP_LOCK_FD"; then
        exec {GRAPHITE_BACKUP_LOCK_FD}<&-
        log_error 'Another Graphite deployment or restore is running.'
        return 1
    fi
}

backup_begin() {
    backup_init_state || return 1
    GRAPHITE_BACKUP_DIR=""
    if [[ "$GRAPHITE_DRY_RUN" == 1 ]]; then
        log_info 'Dry-run: create user configuration snapshot'; return 0
    fi
    [[ "$GRAPHITE_DRY_RUN" == 0 ]] || return 1
    (umask 077; mkdir -p -- "$GRAPHITE_BACKUP_ROOT") || return 1
    backup_init_state || return 1
    GRAPHITE_BACKUP_DIR="$(mktemp -d -- "$GRAPHITE_BACKUP_ROOT/$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX")" || return 1
    (umask 077; mkdir -- "$GRAPHITE_BACKUP_DIR/files" &&
        printf 'format=1\nversion=%s\nuid=%s\nhome=%s\n' "$GRAPHITE_VERSION" "$UID" "$HOME" > "$GRAPHITE_BACKUP_DIR/metadata.conf" &&
        : > "$GRAPHITE_BACKUP_DIR/manifest.tsv") || return 1
    log_info "Snapshot: ${GRAPHITE_BACKUP_DIR##*/}"
}

# Capture before writing; repeated capture preserves the first original.
backup_capture() {
    local rel="$1" kind path existing_type existing_path
    backup_check_path "$rel" || return 1
    path="$HOME/$rel"
    if [[ -L "$path" ]]; then kind=link
    elif [[ -f "$path" ]]; then kind=file
    elif [[ -e "$path" ]]; then log_error "Not a file: $path"; return 1
    else kind=absent; fi
    if [[ "$GRAPHITE_DRY_RUN" == 1 ]]; then
        log_info "Dry-run: capture $kind $rel"; return 0
    fi
    [[ "$GRAPHITE_DRY_RUN" == 0 && -n "${GRAPHITE_BACKUP_DIR:-}" && -f "$GRAPHITE_BACKUP_DIR/manifest.tsv" ]] || return 1
    while IFS=$'\t' read -r existing_type existing_path; do
        [[ "$existing_path" != "$rel" ]] || return 0
    done < "$GRAPHITE_BACKUP_DIR/manifest.tsv"
    if [[ "$kind" != absent ]]; then
        mkdir -p -- "$(dirname -- "$GRAPHITE_BACKUP_DIR/files/$rel")" || return 1
        cp -a -- "$path" "$GRAPHITE_BACKUP_DIR/files/$rel" || return 1
    fi
    printf '%s\t%s\n' "$kind" "$rel" >> "$GRAPHITE_BACKUP_DIR/manifest.tsv"
}

backup_open() {
    local id="$1"
    backup_init_state || return 1
    [[ "$id" =~ ^[0-9]{8}T[0-9]{6}Z-[a-zA-Z0-9]{6}$ ]] || { log_error 'Invalid snapshot ID.'; return 1; }
    GRAPHITE_BACKUP_DIR="$GRAPHITE_BACKUP_ROOT/$id"
    [[ -d "$GRAPHITE_BACKUP_DIR" && ! -L "$GRAPHITE_BACKUP_DIR" && -O "$GRAPHITE_BACKUP_DIR" &&
       $(stat -c '%a' -- "$GRAPHITE_BACKUP_DIR") == 700 &&
       -f "$GRAPHITE_BACKUP_DIR/manifest.tsv" && ! -L "$GRAPHITE_BACKUP_DIR/manifest.tsv" &&
       -f "$GRAPHITE_BACKUP_DIR/metadata.conf" && ! -L "$GRAPHITE_BACKUP_DIR/metadata.conf" ]] || return 1
    grep -Fxq 'format=1' "$GRAPHITE_BACKUP_DIR/metadata.conf" &&
        grep -Fxq "uid=$UID" "$GRAPHITE_BACKUP_DIR/metadata.conf" || return 1
    # Legacy snapshots remain readable; newer snapshots are tied to their HOME.
    if grep -q '^home=' "$GRAPHITE_BACKUP_DIR/metadata.conf"; then
        grep -Fxq "home=$HOME" "$GRAPHITE_BACKUP_DIR/metadata.conf" || {
            log_error 'Snapshot belongs to a different HOME.'; return 1;
        }
    fi
}

backup_list() {
    backup_init_state || return 1
    local dir
    for dir in "$GRAPHITE_BACKUP_ROOT"/*; do
        [[ -d "$dir" && ! -L "$dir" ]] || continue
        printf '%s\n' "${dir##*/}"
    done
}

# Validate the complete manifest before changing any target.
# Restore explicitly replaces current contents, so caller must obtain consent.
backup_restore() {
    local filter="${1:-}" kind rel extra src dst tmp parent i
    local -a kinds=() paths=()
    local -A seen=()
    [[ -z "$filter" ]] || backup_path_allowed "$filter" || return 1
    while IFS=$'\t' read -r kind rel extra || [[ -n "$kind$rel$extra" ]]; do
        [[ -z "$extra" ]] && backup_check_path "$rel" || return 1
        [[ -z "${seen[$rel]+x}" ]] || return 1
        seen["$rel"]=1
        src="$GRAPHITE_BACKUP_DIR/files/$rel"
        dst="$HOME/$rel"
        case "$kind" in
            file) [[ -f "$src" && ! -L "$src" ]] || return 1 ;;
            link) [[ -L "$src" ]] || return 1 ;;
            absent) ;;
            *) return 1 ;;
        esac
        # Backup tree must not contain symlinked ancestors either.
        parent="$(dirname -- "$src")"
        while [[ "$parent" != "$GRAPHITE_BACKUP_DIR" ]]; do
            [[ ! -L "$parent" ]] || return 1
            parent="$(dirname -- "$parent")"
        done
        [[ -z "$filter" || "$filter" == "$rel" ]] || continue
        [[ -L "$dst" || ! -e "$dst" || -f "$dst" ]] || { log_error "Refusing to replace non-file: $dst"; return 1; }
        kinds+=("$kind"); paths+=("$rel")
    done < "$GRAPHITE_BACKUP_DIR/manifest.tsv"
    (( ${#paths[@]} > 0 )) || { log_error 'No matching snapshot entries.'; return 1; }
    [[ "$GRAPHITE_DRY_RUN" == 0 || "$GRAPHITE_DRY_RUN" == 1 ]] || return 1
    for i in "${!paths[@]}"; do
        kind="${kinds[i]}"; rel="${paths[i]}"; dst="$HOME/$rel"
        log_info "Restore $kind: $rel"
        [[ "$GRAPHITE_DRY_RUN" == 0 ]] || continue
        backup_check_path "$rel" || return 1
        if [[ "$kind" == absent ]]; then
            rm -f -- "$dst" || return 1
        else
            mkdir -p -- "$(dirname -- "$dst")" || return 1
            tmp="$(mktemp -d -- "$(dirname -- "$dst")/.graphite-restore-XXXXXX")" || return 1
            if ! cp -a -- "$GRAPHITE_BACKUP_DIR/files/$rel" "$tmp/original" ||
               ! mv -Tf -- "$tmp/original" "$dst"; then
                rm -f -- "$tmp/original"; rmdir -- "$tmp"; return 1
            fi
            rmdir -- "$tmp" || return 1
        fi
    done
}
