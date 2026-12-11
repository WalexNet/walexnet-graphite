#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite
# Copyright (C) 2026 WalexNET
#
# Package management abstraction layer

packages_init() {
    case "${GRAPHITE_PACKAGE_MANAGER:-unknown}" in
        apt)
            require_command apt-get
            require_command apt-cache
            require_command dpkg-query

            source "$GRAPHITE_ROOT/distros/debian.sh"

            GRAPHITE_PACKAGE_BACKEND="debian"
            ;;

        pacman)
            require_command pacman

            source "$GRAPHITE_ROOT/distros/arch.sh"

            GRAPHITE_PACKAGE_BACKEND="arch"
            ;;

        *)
            die "Unsupported package manager."
            ;;
    esac
}

# Prefer an installed alternative before choosing an available package.
package_prefer() {
    local candidate fallback="$1"
    for candidate in "$@"; do
        if package_installed "$candidate"; then printf '%s\n' "$candidate"; return 0; fi
    done
    for candidate in "$@"; do
        if package_available "$candidate"; then printf '%s\n' "$candidate"; return 0; fi
    done
    printf '%s\n' "$fallback"
}

package_resolve() {
    local logical_name="$1"

    case "$logical_name" in
        xz-utils)
            case "$GRAPHITE_PACKAGE_BACKEND" in
                debian) printf '%s\n' xz-utils ;;
                arch) printf '%s\n' xz ;;
            esac
            ;;
        fd)
            case "$GRAPHITE_PACKAGE_BACKEND" in
                debian) printf '%s\n' fd-find ;;
                arch)   printf '%s\n' fd ;;
            esac
            ;;

        python)
            case "$GRAPHITE_PACKAGE_BACKEND" in
                debian) printf '%s\n' "python3" ;;
                arch)   printf '%s\n' "python" ;;
            esac
            ;;

        python-pip)
            case "$GRAPHITE_PACKAGE_BACKEND" in
                debian) printf '%s\n' "python3-pip" ;;
                arch)   printf '%s\n' "python-pip" ;;
            esac
            ;;

        build-tools)
            case "$GRAPHITE_PACKAGE_BACKEND" in
                debian) printf '%s\n' "build-essential" ;;
                arch)   printf '%s\n' "base-devel" ;;
            esac
            ;;

        dns-tools)
            case "$GRAPHITE_PACKAGE_BACKEND" in
                debian) package_prefer bind9-dnsutils dnsutils ;;
                arch)   printf '%s\n' "bind" ;;
            esac
            ;;

        conky)
            case "$GRAPHITE_PACKAGE_BACKEND" in
                debian) package_prefer conky-all conky-std ;;
                arch) printf '%s\n' conky ;;
            esac
            ;;

        ssh-client)
            case "$GRAPHITE_PACKAGE_BACKEND" in
                debian) printf '%s\n' "openssh-client" ;;
                arch)   printf '%s\n' "openssh" ;;
            esac
            ;;

        iproute)
            case "$GRAPHITE_PACKAGE_BACKEND" in
                debian) printf '%s\n' "iproute2" ;;
                arch)   printf '%s\n' "iproute2" ;;
            esac
            ;;

        *)
            printf '%s\n' "$logical_name"
            ;;
    esac
}

package_installed() {
    "${GRAPHITE_PACKAGE_BACKEND}_package_installed" "$1"
}

package_available() {
    "${GRAPHITE_PACKAGE_BACKEND}_package_available" "$1"
}

package_version() {
    "${GRAPHITE_PACKAGE_BACKEND}_package_version" "$1"
}

# Only explicitly supported standalone tools qualify as external.
# Do not infer package equivalence for libraries, toolchains or services.
package_external() {
    local executable
    case "$1" in
        starship|fastfetch) executable=$(type -P "$1") || return 1 ;;
        *) return 1 ;;
    esac
    [[ -f "$executable" && -x "$executable" ]]
}

package_report() {
    local logical_name
    local package
    local version
    local status

    printf '%-24s %-26s %-16s %s\n' \
        "$(menu_text 'COMPONENT' 'COMPONENTE')" "$(menu_text 'PACKAGE' 'PAQUETE')" "$(menu_text 'STATUS' 'ESTADO')" "$(menu_text 'VERSION / PATH' 'VERSIÓN / RUTA')"

    printf '%s\n' \
        '--------------------------------------------------------------------------'

    for logical_name in "$@"; do

        package="$(package_resolve "$logical_name")"

        version="-"

        if package_installed "$package"; then

            status=$(menu_text installed 'instalado')
            version="$(package_version "$package")"

        elif package_external "$logical_name"; then

            status=$(menu_text external 'externo')
            version="$(type -P "$logical_name")"

        elif package_available "$package"; then

            status=$(menu_text available 'disponible')

        else

            status=$(menu_text unavailable 'no disponible')

        fi

        printf '%-24s %-26s %-16s %s\n' \
            "$logical_name" \
            "$package" \
            "$status" \
            "$version"

    done
}

packages_install() {
    local logical_name
    local package

    local -a missing=()
    local -a unavailable=()

    for logical_name in "$@"; do

        package="$(package_resolve "$logical_name")"

        if package_installed "$package"; then

            log_success "Already installed: $package"

        elif package_external "$logical_name"; then

            log_info "External executable retained: $logical_name"

        elif package_available "$package"; then

            missing+=("$package")

        else

            unavailable+=("$package")

        fi

    done

    if (( ${#unavailable[@]} > 0 )); then

        log_error "Unavailable packages: ${unavailable[*]}"
        return 1

    fi

    if (( ${#missing[@]} == 0 )); then

        log_success "All requested packages are installed."
        return 0

    fi

    log_info "Packages to install: ${missing[*]}"

    if [[ "$GRAPHITE_DRY_RUN" == "1" ]]; then

        "${GRAPHITE_PACKAGE_BACKEND}_package_simulate" \
            "${missing[@]}"

        return $?

    fi

    if [[ "$GRAPHITE_DRY_RUN" != "0" ]]; then

        log_error "Invalid dry-run configuration."
        return 1

    fi

    if [[ "$GRAPHITE_PACKAGE_BACKEND" == "arch" ]]; then
        log_warning "$(menu_text 'A full system upgrade may be performed.' 'Puede realizarse una actualización completa del sistema.')"
    fi

    confirm "$(menu_text 'Continue with package installation?' '¿Continuar con la instalación de paquetes?')" ||
        return 1

    "${GRAPHITE_PACKAGE_BACKEND}_package_install" \
        "${missing[@]}"
}

# Explicit dependency phase: never install optional packages unless requested.
# Selection is recalculated from the local package database on every invocation.
packages_selected_missing() {
    local include_optional="$1" logical package
    local -A seen=()
    [[ "$include_optional" == 0 || "$include_optional" == 1 ]] || return 1
    for logical in "${GRAPHITE_REQUIRED_PACKAGES[@]}"; do
        package=$(package_resolve "$logical") || return 1
        [[ ! ${seen[$package]+x} ]] || continue
        seen[$package]=1
        if package_installed "$package"; then continue; fi
        if ! package_available "$package"; then
            log_error "Required package unavailable: $package" >&2
            return 1
        fi
        printf '%s\n' "$package"
    done
    if [[ "$include_optional" == 1 ]]; then
        for logical in "${GRAPHITE_OPTIONAL_PACKAGES[@]}"; do
            package=$(package_resolve "$logical") || return 1
            [[ ! ${seen[$package]+x} ]] || continue
            seen[$package]=1
            if package_installed "$package"; then continue; fi
            if package_external "$logical"; then continue; fi
            if ! package_available "$package"; then
                log_warning "Skipping unavailable optional package: $package"
                continue
            fi
            printf '%s\n' "$package"
        done
    fi
}

# This operation deliberately does not write or restore user configurations.
packages_dependency_phase() (
    local include_optional="$1" mode="$2" selection package
    local -a missing=()
    selection=$(packages_selected_missing "$include_optional") || return 1
    if [[ -z "$selection" ]]; then
        log_success 'No package installation required.'
        return 0
    fi
    mapfile -t missing <<< "$selection"
    for package in "${missing[@]}"; do
        [[ "$package" =~ ^[a-zA-Z0-9][a-zA-Z0-9.+_-]*$ ]] || return 1
    done
    log_info "Packages explicitly requested: ${missing[*]}"
    if [[ "$GRAPHITE_PACKAGE_BACKEND" == arch ]]; then
        log_warning "$(menu_text 'Pacman preview uses current local sync databases; it is not a full upgrade simulation.' 'La simulación de Pacman usa las bases locales; no simula toda la actualización.')"
        log_warning "$(menu_text 'Actual installation uses pacman -Syu --needed (full system upgrade possible).' 'La instalación usa pacman -Syu --needed (puede actualizar todo el sistema).')"
    fi
    "${GRAPHITE_PACKAGE_BACKEND}_package_simulate" "${missing[@]}" || return 1
    case "$mode" in
        preview) return 0 ;;
        install) ;;
        *) return 1 ;;
    esac
    [[ -t 0 ]] || { log_error 'Package installation requires an interactive terminal.'; return 1; }
    require_non_root
    require_command sudo
    log_warning "$(menu_text 'Package changes are not covered by Graphite configuration snapshots or rollback.' 'Los cambios de paquetes no están cubiertos por las copias ni la reversión de configuraciones de Graphite.')"
    confirm "$(menu_text 'Install the listed packages (and package-manager dependencies/updates)?' '¿Instalar los paquetes indicados y sus dependencias o actualizaciones?')" || return 1
    GRAPHITE_DRY_RUN=0
    if ! "${GRAPHITE_PACKAGE_BACKEND}_package_install" "${missing[@]}"; then
        log_error 'Package manager failed; no configuration deployment was attempted.'
        return 1
    fi
    for package in "${missing[@]}"; do
        package_installed "$package" || { log_error "Package not installed: $package"; return 1; }
    done
    log_success 'Package installation completed. Run a fresh configuration plan before --apply.'
)
