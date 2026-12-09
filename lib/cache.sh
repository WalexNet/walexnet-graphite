#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bat cache: preserve only files replaced by this transaction.
cache_target() {
    local dir="${XDG_CACHE_HOME:-$HOME/.cache}/bat"
    [[ ${BAT_CACHE_PATH:-$dir} == "$dir" ]] || { log_error 'Custom BAT_CACHE_PATH is unsupported.'; return 1; }
    backup_safe_directory_path "$dir" || return 1
    [[ ! -e "$dir" || -O "$dir" ]] || return 1
    printf '%s\n' "$dir"
}
cache_prepare_publish() {
    local stage="$1" dir file name kind j="$GRAPHITE_BACKUP_DIR/bat-journal"
    dir=$(cache_target) || return 1
    mkdir -m 700 -- "$j" || return 1
    mkdir -m 700 -- "$j/original" || return 1
    printf '%s\n' "$dir" > "$j/target" || return 1
    : > "$j/files" || return 1
    for file in "$stage"/*; do
        [[ -f "$file" && ! -L "$file" ]] || return 1
        name=${file##*/}
        [[ "$name" =~ ^[a-zA-Z0-9_-][a-zA-Z0-9_.-]*$ ]] || return 1
        if [[ -L "$dir/$name" || ( -e "$dir/$name" && ! -f "$dir/$name" ) ]]; then return 1; fi
        if [[ -f "$dir/$name" ]]; then
            kind=file
            cp -a -- "$dir/$name" "$j/original/$name" || return 1
        else kind=absent; fi
        printf '%s\t%s\n' "$kind" "$name" >> "$j/files" || return 1
    done
    [[ -s "$j/files" ]] || return 1
    # No destination writes before the complete journal exists.
    : > "$j/ready" || return 1
    mkdir -p -- "$dir" || return 1
    while IFS=$'\t' read -r kind name; do
        cache_replace "$stage/$name" "$dir/$name" || return 1
    done < "$j/files"
}
cache_replace() {
    local src="$1" dst="$2" tmp
    backup_safe_directory_path "${dst%/*}" || return 1
    [[ ! -L "$dst" && ( ! -e "$dst" || -f "$dst" ) ]] || return 1
    tmp=$(mktemp -- "${dst%/*}/.graphite-cache-XXXXXX") || return 1
    if ! cp -p -- "$src" "$tmp" || ! mv -Tf -- "$tmp" "$dst"; then
        rm -f -- "$tmp"; return 1
    fi
}
cache_restore() {
    local j="$GRAPHITE_BACKUP_DIR/bat-journal" dir kind name extra
    local -A seen=()
    [[ -e "$j" || -L "$j" ]] || return 0
    [[ -d "$j" && ! -L "$j" ]] || return 1
    [[ -e "$j/ready" ]] || return 0
    [[ -f "$j/ready" && ! -L "$j/ready" && -f "$j/target" && ! -L "$j/target" && -f "$j/files" && ! -L "$j/files" && -d "$j/original" && ! -L "$j/original" ]] || return 1
    dir=$(cache_target) || return 1
    [[ $(cat -- "$j/target") == "$dir" ]] || { log_error 'Bat cache location differs from snapshot.'; return 1; }
    while IFS=$'\t' read -r kind name extra; do
        [[ -z "$extra" && "$name" =~ ^[a-zA-Z0-9_-][a-zA-Z0-9_.-]*$ && ! ${seen[$name]+x} ]] || return 1
        seen[$name]=1
        [[ ! -L "$dir/$name" && ( ! -e "$dir/$name" || -f "$dir/$name" ) ]] || return 1
        case "$kind" in
            file) [[ -f "$j/original/$name" && ! -L "$j/original/$name" ]] || return 1 ;;
            absent) ;;
            *) return 1 ;;
        esac
    done < "$j/files"
    while IFS=$'\t' read -r kind name; do
        log_info "Restore Bat cache $kind: $name"
        [[ "$GRAPHITE_DRY_RUN" == 0 ]] || continue
        if [[ "$kind" == file ]]; then
            mkdir -p -- "$dir" && cache_replace "$j/original/$name" "$dir/$name" || return 1
        else rm -f -- "$dir/$name" || return 1; fi
    done < "$j/files"
}
