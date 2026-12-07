#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Explicit actions; the caller must select components from a validated plan.
actions_verify_vendor() (
    local dir="$GRAPHITE_ROOT/vendor/zsh-transient-prompt" file
    [[ -d "$dir" && ! -L "$dir" && ! -L "$GRAPHITE_ROOT/vendor" ]] || return 1
    for file in LICENSE transient-prompt.zsh-theme SHA256SUMS; do
        if [[ ! -f "$dir/$file" || -L "$dir/$file" || ! -s "$dir/$file" ]]; then
            printf 'Missing, empty or unsafe vendor file: %s\n' "$file" >&2
            return 1
        fi
    done
    cd -- "$dir" || return 1
    # Accept only the two expected checksum records, not arbitrary paths.
    [[ $(wc -l < SHA256SUMS) -eq 2 ]] || return 1
    LC_ALL=C grep -Eq '^[0-9a-f]{64}  LICENSE$' SHA256SUMS || return 1
    LC_ALL=C grep -Eq '^[0-9a-f]{64}  transient-prompt\.zsh-theme$' SHA256SUMS || return 1
    sha256sum --check --strict SHA256SUMS || return 1
    if command -v zsh >/dev/null 2>&1; then
        zsh -f -n ./transient-prompt.zsh-theme || return 1
    fi
    return 0
)

actions_bat_command() {
    if command -v bat >/dev/null 2>&1; then printf '%s\n' bat
    elif command -v batcat >/dev/null 2>&1; then printf '%s\n' batcat
    else return 1; fi
}

actions_bat_cache() {
    local cmd dir="$HOME/.config/bat"
    cmd=$(actions_bat_command) || return 1
    case "${GRAPHITE_DRY_RUN:-1}" in
        1) printf 'Dry-run: %s cache --build (config: %s)\n' "$cmd" "$dir" ;;
        0) [[ -f "$dir/themes/walexnet-graphite.tmTheme" ]] || return 1
           [[ ${XDG_CONFIG_HOME:-$HOME/.config} == "$HOME/.config" ]] || return 1
           env -u BAT_THEME -u BAT_CACHE_PATH BAT_CONFIG_DIR="$dir" BAT_CONFIG_PATH="$dir/config" "$cmd" cache --build ;;
        *) return 1 ;;
    esac
}

actions_plan() {
    local selected="$1" plan
    plan=$(manifest_plan "$selected") || return 1
    if grep -q $'^candidate\tterminal\tzsh\t' <<< "$plan"; then
        actions_verify_vendor || return 1
        printf 'Dry-run: deploy verified transient prompt and LICENSE with Zsh\n'
        local cmd
        for cmd in fzf zoxide starship; do
            if command -v "$cmd" >/dev/null 2>&1; then printf 'Available: %s\n' "$cmd"; else printf 'Optional missing: %s\n' "$cmd"; fi
        done
    fi
    if grep -q $'^candidate\tterminal\tfastfetch\t' <<< "$plan"; then
        printf 'Dry-run: enable graphite_fetch (Kitty PNG / terminal text / redirected no logo)\n'
    fi
    if grep -q $'^candidate\tcore\tbat\t' <<< "$plan"; then
        GRAPHITE_DRY_RUN=1 actions_bat_cache || return 1
    fi
}
