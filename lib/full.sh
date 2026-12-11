#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite - full-profile selection and dependency planning

# Full mode is profile-based; ordinary module selection remains unchanged.
full_prepare_selection() {
    (( ${#GRAPHITE_REQUESTED_MODULES[@]} == 0 )) || return 1
    GRAPHITE_SELECTED_PROFILE=${GRAPHITE_SELECTED_PROFILE:-$GRAPHITE_PROFILE}
    case "$GRAPHITE_SELECTED_PROFILE" in
        workstation|lightweight)
            GRAPHITE_REQUESTED_MODULES=(networking desktop) ;;
        server)
            GRAPHITE_REQUESTED_MODULES=(networking) ;;
        *) return 1 ;;
    esac
}

# Filter logical names before resolving distro package names.
full_prepare_packages() {
    local logical
    local -a required=() optional=()
    for logical in "${GRAPHITE_REQUIRED_PACKAGES[@]}"; do
        case "$logical" in fpc|lazarus) continue ;; esac
        required+=("$logical")
    done
    for logical in "${GRAPHITE_OPTIONAL_PACKAGES[@]}"; do
        case "$logical" in fpc|lazarus) continue ;; esac
        optional+=("$logical")
    done
    GRAPHITE_REQUIRED_PACKAGES=("${required[@]}")
    GRAPHITE_OPTIONAL_PACKAGES=("${optional[@]}" fd)
    if [[ ${GRAPHITE_SELECTED_PROFILE:-server} != server ]]; then
        GRAPHITE_REQUIRED_PACKAGES+=(fontconfig xz-utils)
    fi
    modules_deduplicate
}

# Keep package operations separate from configuration transactions.
full_install_dependencies() {
    packages_dependency_phase 1 install || return 1
    local logical package
    for logical in "${GRAPHITE_REQUIRED_PACKAGES[@]}"; do
        package=$(package_resolve "$logical") || return 1
        package_installed "$package" || { log_error "Required package not installed: $package"; return 1; }
    done
}

# Verify key executable availability, including aliases implemented as links.
full_verify_environment() (
    export PATH="$HOME/.local/bin:$PATH"
    local cmd failed=0
    for cmd in zsh starship fastfetch eza bat fd fzf zoxide vim micro; do
        if type -P "$cmd" >/dev/null; then log_success "Available: $cmd"; else log_error "Missing executable: $cmd"; failed=1; fi
    done
    if [[ "$GRAPHITE_SELECTED_PROFILE" != server ]]; then
        local plan
        plan=$(fonts_plan) || return 1
        [[ "$plan" == existing$'\t'* ]] || failed=1
    fi
    (( failed == 0 ))
)
