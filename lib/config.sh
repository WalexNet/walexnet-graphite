#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite - user configuration deployment

# Requires common.sh and backup.sh. Paths are relative to configs/ and HOME.
config_install_file() {
    local source_rel="$1" rel="$2" mode="${3:-644}"
    local src dst parent tmp actual_mode
    [[ "$GRAPHITE_DRY_RUN" == 0 || "$GRAPHITE_DRY_RUN" == 1 ]] || return 1
    [[ "$source_rel" =~ ^[a-zA-Z0-9._/-]+$ && "$source_rel" != /* &&
       "$source_rel" != */ && "/$source_rel/" != *'/../'* &&
       "/$source_rel/" != *'/./'* && "$source_rel" != *//* ]] || {
        log_error "Invalid source: $source_rel"; return 1;
    }
    [[ "$mode" == 644 || "$mode" == 600 ]] || {
        log_error "Unsupported file mode: $mode"; return 1;
    }
    case "$source_rel" in
        vendor/zsh-transient-prompt/LICENSE|vendor/zsh-transient-prompt/transient-prompt.zsh-theme)
            [[ "$rel" == ".config/zsh/zsh-transient-prompt/${source_rel##*/}" ]] || return 1
            src="$GRAPHITE_ROOT/$source_rel" ;;
        *) src="$GRAPHITE_ROOT/configs/$source_rel" ;;
    esac
    dst="$HOME/$rel"
    [[ -f "$src" && ! -L "$src" ]] || { log_error "Missing or unsafe source: $src"; return 1; }
    parent="$(dirname -- "$src")"
    while [[ "$parent" != "$GRAPHITE_ROOT" ]]; do
        [[ ! -L "$parent" ]] || { log_error "Linked source directory: $parent"; return 1; }
        parent="$(dirname -- "$parent")"
    done
    backup_check_path "$rel" || return 1
    # Do not silently break dotfile managers or overwrite special files.
    if [[ -L "$dst" || ( -e "$dst" && ! -f "$dst" ) ]]; then
        log_error "Refusing to replace non-regular file or symlink: $dst"; return 1
    fi
    if [[ -f "$dst" ]]; then
        actual_mode="$(stat -c '%a' -- "$dst")" || return 1
        if cmp -s -- "$src" "$dst" && [[ "$actual_mode" == "$mode" ]]; then
            log_info "Unchanged: $rel"; return 0
        fi
    fi
    if [[ "$GRAPHITE_DRY_RUN" == 1 ]]; then
        backup_capture "$rel" || return 1
        log_info "Dry-run: install $source_rel -> $rel (mode $mode)"
        return 0
    fi
    # A caller must explicitly begin a snapshot before changing files.
    [[ -n "${GRAPHITE_BACKUP_DIR:-}" && -f "$GRAPHITE_BACKUP_DIR/manifest.tsv" ]] || {
        log_error 'No active snapshot.'; return 1;
    }
    backup_capture "$rel" || return 1
    backup_check_path "$rel" || return 1
    parent="$(dirname -- "$dst")"
    mkdir -p -- "$parent" || return 1
    tmp="$(mktemp -- "$parent/.graphite-install-XXXXXX")" || return 1
    if ! install -m "$mode" -- "$src" "$tmp" || ! mv -Tf -- "$tmp" "$dst"; then
        rm -f -- "$tmp"
        log_error "Cannot install: $rel"; return 1
    fi
    log_success "Installed: $rel"
}
