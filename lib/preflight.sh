#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Read-only preflight. Requires manifest, config, backup and actions libraries.
preflight_configs() (
    local selected="$1" plan state mod component src dst count=0
    export GRAPHITE_DRY_RUN=1
    # The current manifest uses HOME-relative paths, not arbitrary XDG roots.
    [[ ${XDG_CONFIG_HOME:-$HOME/.config} == "$HOME/.config" &&
       ${XDG_DATA_HOME:-$HOME/.local/share} == "$HOME/.local/share" &&
       ${ZDOTDIR:-$HOME} == "$HOME" ]] || {
        log_error 'Custom XDG_CONFIG_HOME, XDG_DATA_HOME or ZDOTDIR: deployment not supported yet.'; return 1;
    }
    [[ "$HOME" == /* && -d "$HOME" && ! -L "$HOME" ]] || return 1
    backup_init_state || return 1
    plan=$(manifest_plan "$selected") || return 1
    while IFS=$'\t' read -r state mod component src dst; do
        [[ "$state" == candidate ]] || continue
        config_install_file "$src" "$dst" 644 || return 1
        count=$((count+1))
    done <<< "$plan"
    actions_plan "$selected" || return 1
    printf 'Preflight passed: %s candidate files. No changes made.\n' "$count"
)
