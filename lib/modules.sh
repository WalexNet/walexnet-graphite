#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite
# Copyright (C) 2026 WalexNET

GRAPHITE_AVAILABLE_MODULES=(
    core
    terminal
    editors
    development
    networking
    desktop
)

GRAPHITE_REQUIRED_PACKAGES=()
GRAPHITE_OPTIONAL_PACKAGES=()

module_valid() {
    local requested="$1"
    local module

    for module in "${GRAPHITE_AVAILABLE_MODULES[@]}"; do
        if [[ "$module" == "$requested" ]]; then
            return 0
        fi
    done

    return 1
}

module_description() {
    case "$1" in
        core)
            printf '%s\n' "Basic command-line tools"
            ;;
        terminal)
            printf '%s\n' "Zsh, prompt and shell integration"
            ;;
        editors)
            printf '%s\n' "Micro and Vim editors"
            ;;
        development)
            printf '%s\n' "Development tools and compilers"
            ;;
        networking)
            printf '%s\n' "Network administration tools"
            ;;
        desktop)
            printf '%s\n' "Optional graphical applications"
            ;;
    esac
}

modules_list() {
    local module

    printf '%-18s %s\n' \
        "MODULE" "DESCRIPTION"

    printf '%s\n' \
        '----------------------------------------------------------'

    for module in "${GRAPHITE_AVAILABLE_MODULES[@]}"; do
        printf '%-18s %s\n' \
            "$module" \
            "$(module_description "$module")"
    done
}

module_load() {
    local module="$1"
    local module_file

    module_valid "$module" ||
        die "Unknown module: $module"

    module_file="$GRAPHITE_ROOT/modules/$module.sh"

    [[ -r "$module_file" ]] ||
        die "Module file not found: $module_file"

    source "$module_file"

    declare -F "module_${module}_required" >/dev/null ||
        die "Invalid required package function: $module"

    declare -F "module_${module}_optional" >/dev/null ||
        die "Invalid optional package function: $module"
}

modules_collect() {
    local module
    local output
    local package

    GRAPHITE_REQUIRED_PACKAGES=()
    GRAPHITE_OPTIONAL_PACKAGES=()

    for module in "$@"; do

        module_load "$module"

        output="$("module_${module}_required")" ||
            die "Cannot read required packages: $module"

        if [[ -n "$output" ]]; then
            while IFS= read -r package; do
                [[ -n "$package" ]] &&
                    GRAPHITE_REQUIRED_PACKAGES+=("$package")
            done <<< "$output"
        fi

        output="$("module_${module}_optional")" ||
            die "Cannot read optional packages: $module"

        if [[ -n "$output" ]]; then
            while IFS= read -r package; do
                [[ -n "$package" ]] &&
                    GRAPHITE_OPTIONAL_PACKAGES+=("$package")
            done <<< "$output"
        fi

    done

    modules_deduplicate
}

modules_deduplicate() {
    local logical_name
    local package

    local -A seen=()
    local -a required=()
    local -a optional=()

    # Required packages take precedence.

    for logical_name in "${GRAPHITE_REQUIRED_PACKAGES[@]}"; do

        package="$(package_resolve "$logical_name")"

        if [[ -z "${seen[$package]+x}" ]]; then
            seen["$package"]=1
            required+=("$logical_name")
        fi

    done

    for logical_name in "${GRAPHITE_OPTIONAL_PACKAGES[@]}"; do

        package="$(package_resolve "$logical_name")"

        if [[ -z "${seen[$package]+x}" ]]; then
            seen["$package"]=1
            optional+=("$logical_name")
        fi

    done

    GRAPHITE_REQUIRED_PACKAGES=("${required[@]}")
    GRAPHITE_OPTIONAL_PACKAGES=("${optional[@]}")
}

modules_show_plan() {
    local logical_name
    local package

    local installed=0
    local external=0
    local missing=0
    local required_unavailable=0
    local optional_unavailable=0

    section "$(menu_text 'Required packages' 'Paquetes obligatorios')"

    if (( ${#GRAPHITE_REQUIRED_PACKAGES[@]} > 0 )); then
        package_report "${GRAPHITE_REQUIRED_PACKAGES[@]}"
    else
        log_info "$(menu_text 'No required packages.' 'No hay paquetes obligatorios.')"
    fi

    section "$(menu_text 'Optional packages' 'Paquetes opcionales')"

    if (( ${#GRAPHITE_OPTIONAL_PACKAGES[@]} > 0 )); then
        package_report "${GRAPHITE_OPTIONAL_PACKAGES[@]}"
    else
        log_info "$(menu_text 'No optional packages.' 'No hay paquetes opcionales.')"
    fi

    for logical_name in "${GRAPHITE_REQUIRED_PACKAGES[@]}"; do

        package="$(package_resolve "$logical_name")"

        if package_installed "$package"; then
            installed=$((installed + 1))

        elif package_available "$package"; then
            missing=$((missing + 1))

        else
            required_unavailable=$((required_unavailable + 1))
        fi

    done

    for logical_name in "${GRAPHITE_OPTIONAL_PACKAGES[@]}"; do

        package="$(package_resolve "$logical_name")"

        if package_installed "$package"; then
            installed=$((installed + 1))

        elif package_external "$logical_name"; then
            external=$((external + 1))

        elif package_available "$package"; then
            missing=$((missing + 1))

        else
            optional_unavailable=$((optional_unavailable + 1))
        fi

    done

    section "$(menu_text 'Installation summary' 'Resumen de instalación')"

    printf '%-30s %s\n' \
        "$(menu_text 'Already installed:' 'Ya instalados:')" "$installed" \
        "$(menu_text 'External executables:' 'Ejecutables externos:')" "$external" \
        "$(menu_text 'Available for installation:' 'Disponibles para instalar:')" "$missing" \
        "$(menu_text 'Unavailable required packages:' 'Obligatorios no disponibles:')" "$required_unavailable" \
        "$(menu_text 'Unavailable optional packages:' 'Opcionales no disponibles:')" "$optional_unavailable"

    if (( optional_unavailable > 0 )); then
        log_warning "$(menu_text 'Unavailable optional packages will be skipped.' 'Se omitirán los paquetes opcionales no disponibles.')"
    fi

    if (( required_unavailable > 0 )); then
        log_error "$(menu_text 'Required packages are unavailable.' 'Hay paquetes obligatorios no disponibles.')"
        return 1
    fi

    log_success "$(menu_text 'Package availability check completed.' 'Comprobación de paquetes completada.')"
    log_info "$(menu_text 'No packages or configuration files were modified.' 'No se han modificado paquetes ni archivos de configuración.')"
}
