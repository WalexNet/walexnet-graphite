#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Read-only configuration inventory. No deployment functions here.
manifest_plan() {
    local selected="$1" file="$GRAPHITE_ROOT/configs/manifest.tsv"
    local mod component cmds src dst mode status extra cmd found result item
    local -a alternatives requested
    local -A seen=()
    IFS=, read -r -a requested <<< "$selected"
    [[ -n "$selected" && "$selected" != *, && "$selected" != ,* && "$selected" != *,,* ]] || return 1
    for item in "${requested[@]}"; do
        case "$item" in core|terminal|editors|desktop|development|networking) ;; *) printf 'Invalid module: %s\n' "$item" >&2; return 1;; esac
    done
    [[ -f "$file" && ! -L "$file" ]] || return 1
    while IFS=$'\t' read -r mod component cmds src dst mode status extra; do
        [[ -z "$mod" || "$mod" == \#* ]] && continue
        case "$mod" in core|terminal|editors|desktop) ;; *) return 1;; esac
        [[ -z "$extra" && "$component" =~ ^[a-zA-Z0-9_-]+$ && "$cmds" =~ ^[a-zA-Z0-9_-]+(\|[a-zA-Z0-9_-]+)*$ && "$mode" == 644 ]] || return 1
        case "$status" in ready|manual|experimental) ;; *) return 1;; esac
        for item in "$src" "$dst"; do
            [[ "$item" =~ ^[a-zA-Z0-9._/-]+$ && "$item" != /* && "$item" != */ && "/$item/" != *'/../'* && "/$item/" != *'/./'* && "$item" != *//* ]] || return 1
        done
        case "$dst" in
            .config/zsh/local.zsh|.config/zsh/aliases.local.zsh|.config/kitty/local.conf|.config/kitty/sessions/*|.config/micro/buffers/*) printf 'Personal destination: %s\n' "$dst" >&2; return 1 ;;
        esac
        [[ ! ${seen[$dst]+present} ]] || { printf 'Duplicate destination: %s\n' "$dst" >&2; return 1; }
        seen[$dst]=1
        [[ ",$selected," == *",$mod,"* ]] || continue
        # The profile marker is deployed only by an explicit full installation.
        if [[ "$dst" == .config/zsh/graphite-profile ]]; then
            [[ ${GRAPHITE_PLAN_MODE:-} == --full ]] || continue
            case "${GRAPHITE_SELECTED_PROFILE:-}" in
                workstation|lightweight|server) src="zsh/profiles/$GRAPHITE_SELECTED_PROFILE" ;;
                *) return 1 ;;
            esac
        fi
        [[ -f "$GRAPHITE_ROOT/configs/$src" && ! -L "$GRAPHITE_ROOT/configs/$src" ]] || { printf 'Missing source: %s\n' "$src" >&2; return 1; }
        found=0
        IFS='|' read -r -a alternatives <<< "$cmds"
        for cmd in "${alternatives[@]}"; do
            if command -v "$cmd" >/dev/null 2>&1; then found=1; break; fi
        done
        if [[ ${GRAPHITE_EXCLUDE_LAZARUS:-0} == 1 && "$component" == lazarus ]]; then result=excluded
        elif [[ "$status" != ready ]]; then result="$status"
        elif [[ "$mod" == desktop && -z ${DISPLAY:-} && -z ${WAYLAND_DISPLAY:-} ]]; then result=no-desktop-session
        elif [[ "$found" == 0 ]]; then result=missing-command
        else result=candidate; fi
        printf '%s\t%s\t%s\t%s\t%s\n' "$result" "$mod" "$component" "$src" "$dst"
    done < "$file"
}
