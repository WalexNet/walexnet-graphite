#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Read-only uninstall planning. No writes to HOME or snapshots.
uninstall_plan() (
    local selected="$1" index mod component dst kind original hash mode first last action actual src parent
    local -A allowed=()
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
                if [[ "$component" == bat && ( "$action" == restore || "$action" == remove ) ]]; then action=defer-bat-cache; fi
            fi
        fi
        printf '%s\t%s\t%s\t%s\t%s\n' "$mod" "$component" "$action" "$dst" "$first"
    done <<< "$index"
)
