#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite
# Copyright (C) 2026 WalexNET

set -euo pipefail

SCRIPT_DIR="$(
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &&
    pwd -P
)"

source "$SCRIPT_DIR/lib/common.sh"
source "$SCRIPT_DIR/lib/detect.sh"
source "$SCRIPT_DIR/lib/packages.sh"
source "$SCRIPT_DIR/lib/profiles.sh"
source "$SCRIPT_DIR/lib/modules.sh"
source "$SCRIPT_DIR/lib/full.sh"
for library in backup config manifest actions preflight transaction compatibility fonts shell menu; do
    source "$SCRIPT_DIR/lib/$library.sh"
done

# Planning remains the default.
GRAPHITE_DRY_RUN=1

GRAPHITE_ACTION="help"
GRAPHITE_PLAN_MODE=""
GRAPHITE_WITH_OPTIONAL=0
GRAPHITE_SELECTED_PROFILE=""
GRAPHITE_REQUESTED_MODULES=()
GRAPHITE_SELECTED_MODULES=()

show_help() {
    cat <<EOF
$GRAPHITE_NAME $GRAPHITE_VERSION

Modular Linux terminal and development environment configuration toolkit.

Usage:
    ./install.sh [OPTIONS]

General options:
    -h, --help           Show this help
    -v, --version        Show Graphite version
    --detect             Detect system and hardware
    --packages           Audit package availability

Profiles and modules:
    --list-profiles      List available profiles
    --list-modules       List available modules
    --profile NAME       Select an installation profile
    --modules LIST       Select additional or custom modules
    --dry-run            Generate package and configuration plans
    --sandbox            Deploy configuration files in a temporary HOME
    --apply              Deploy configurations for installed applications
    --install-packages   Install missing required packages only
    --package-plan       Preview dependency installation without writing
    --full-plan          Preview full-profile packages (excludes FPC and Lazarus)
    --full               Install full-profile packages and configurations
    --menu               Open the interactive installation menu
    --with-optional      Include available optional packages in either package mode

Examples:
    ./install.sh
    ./install.sh --full
    ./install.sh --detect
    ./install.sh --packages

    ./install.sh --profile workstation --dry-run

    ./install.sh --profile workstation \\
        --modules networking,desktop --dry-run

    ./install.sh --modules terminal,editors --dry-run

License:
    GNU General Public License v3.0 or later

The sandbox does not install packages or modify your actual HOME.
--apply never installs packages; it requires interactive confirmation.
EOF
}

parse_arguments() {
    local -a parsed_modules=()

    while (( $# > 0 )); do

        case "$1" in

            -h|--help)
                GRAPHITE_ACTION="help"
                ;;

            -v|--version)
                GRAPHITE_ACTION="version"
                ;;

            --menu)
                GRAPHITE_ACTION="menu"
                ;;

            --detect)
                GRAPHITE_ACTION="detect"
                ;;

            --packages)
                GRAPHITE_ACTION="packages"
                ;;

            --list-profiles)
                GRAPHITE_ACTION="list-profiles"
                ;;

            --list-modules)
                GRAPHITE_ACTION="list-modules"
                ;;

            --profile)
                (( $# >= 2 )) ||
                    die "Missing profile name."

                profile_valid "$2" ||
                    die "Unknown profile: $2"

                GRAPHITE_SELECTED_PROFILE="$2"
                GRAPHITE_ACTION="plan"
                shift
                ;;

            --modules)
                (( $# >= 2 )) ||
                    die "Missing module list."

                [[ -n "$2" && "$2" != ,* &&
                   "$2" != *, && "$2" != *,,* ]] ||
                    die "Invalid module list."

                IFS=',' read -r -a parsed_modules <<< "$2"

                local module

                for module in "${parsed_modules[@]}"; do
                    module_valid "$module" ||
                        die "Unknown module: $module"

                    GRAPHITE_REQUESTED_MODULES+=("$module")
                done

                GRAPHITE_ACTION="plan"
                shift
                ;;

            --dry-run|--sandbox|--apply|--install-packages|--package-plan|--full-plan|--full)
                [[ -z "$GRAPHITE_PLAN_MODE" || "$GRAPHITE_PLAN_MODE" == "$1" ]] ||
                    die "Choose only one execution mode."
                GRAPHITE_PLAN_MODE="$1"
                GRAPHITE_DRY_RUN=1
                GRAPHITE_ACTION="plan"
                ;;

            --with-optional)
                GRAPHITE_WITH_OPTIONAL=1
                ;;

            *)
                die "Unknown option: $1"
                ;;

        esac

        shift

    done
    if [[ "$GRAPHITE_WITH_OPTIONAL" == 1 && ( "$GRAPHITE_ACTION" != plan || ( "$GRAPHITE_PLAN_MODE" != --install-packages && "$GRAPHITE_PLAN_MODE" != --package-plan ) ) ]]; then
        die "--with-optional requires --install-packages or --package-plan."
    fi
    if [[ "$GRAPHITE_PLAN_MODE" == --install-packages || "$GRAPHITE_PLAN_MODE" == --package-plan ]]; then
        [[ "$GRAPHITE_ACTION" == plan ]] || die "Conflicting actions."
    fi
}

select_modules() {
    local module
    local -A seen=()

    local -a candidates=()

    if [[ -n "$GRAPHITE_SELECTED_PROFILE" ]]; then

        profile_load "$GRAPHITE_SELECTED_PROFILE"

        candidates+=("${PROFILE_MODULES[@]}")

    elif (( ${#GRAPHITE_REQUESTED_MODULES[@]} == 0 )); then

        profile_load "$GRAPHITE_PROFILE"

        candidates+=("${PROFILE_MODULES[@]}")

    else

        GRAPHITE_SELECTED_PROFILE="custom"

    fi

    candidates+=("${GRAPHITE_REQUESTED_MODULES[@]}")

    GRAPHITE_SELECTED_MODULES=()

    for module in "${candidates[@]}"; do

        module_valid "$module" ||
            die "Unknown module: $module"

        if [[ -z "${seen[$module]+x}" ]]; then

            seen["$module"]=1

            GRAPHITE_SELECTED_MODULES+=("$module")

        fi

    done
}

initialize_system() {
    require_non_root

    show_banner

    detect_system
    packages_init
}

audit_packages() {
    section "Package management"

    printf '%-24s %s\n' \
        "$(menu_text 'Package manager:' 'Gestor de paquetes:')" "$GRAPHITE_PACKAGE_MANAGER" \
        "Package backend:" "$GRAPHITE_PACKAGE_BACKEND"

    section "Core packages"

    package_report \
        zsh starship fastfetch eza bat \
        fzf zoxide curl git \
        zsh-autosuggestions \
        zsh-syntax-highlighting

    section "Editors"

    package_report micro vim geany

    section "Development packages"

    package_report \
        python python-pip build-tools \
        shellcheck jq fpc lazarus

    section "Networking packages"

    package_report \
        ssh-client dns-tools iproute \
        iperf3 tcpdump nmap

    section "Desktop packages"

    package_report kitty xfce4-terminal conky

    printf '\n'
    log_success "Package audit completed."
}

installation_plan() {
    initialize_system

    GRAPHITE_PLAN_MODE=${GRAPHITE_PLAN_MODE:---dry-run}
    local GRAPHITE_EXCLUDE_LAZARUS=0
    if [[ "$GRAPHITE_PLAN_MODE" == --full-plan || "$GRAPHITE_PLAN_MODE" == --full ]]; then
        GRAPHITE_EXCLUDE_LAZARUS=1
        full_prepare_selection || die "Invalid full installation profile or modules."
    fi
    select_modules
    if [[ "$GRAPHITE_EXCLUDE_LAZARUS" == 1 ]]; then
        PROFILE_MODULES=("${GRAPHITE_SELECTED_MODULES[@]}")
    fi

    section "$(menu_text 'Installation plan' 'Plan de instalación')"

    printf '%-24s %s\n' \
        "$(menu_text 'Mode:' 'Modo:')" "${GRAPHITE_PLAN_MODE#--}" \
        "$(menu_text 'Distribution:' 'Distribución:')" "$GRAPHITE_OS_NAME" \
        "$(menu_text 'Package manager:' 'Gestor de paquetes:')" "$GRAPHITE_PACKAGE_MANAGER" \
        "$(menu_text 'Detected profile:' 'Perfil detectado:')" "$GRAPHITE_PROFILE" \
        "$(menu_text 'Selected profile:' 'Perfil seleccionado:')" "$GRAPHITE_SELECTED_PROFILE"

    section "$(menu_text 'Selected modules' 'Módulos seleccionados')"

    local module

    for module in "${GRAPHITE_SELECTED_MODULES[@]}"; do

        printf '  %-16s %s\n' \
            "$module" \
            "$(module_description "$module")"

    done

    if profile_valid "$GRAPHITE_SELECTED_PROFILE"; then
        profile_show
    fi

    if [[ "$GRAPHITE_DMS" != "not-detected" ]]; then
        log_info "$(menu_text 'DMS configuration is protected.' 'La configuración de DMS está protegida.')"
    fi

    modules_collect "${GRAPHITE_SELECTED_MODULES[@]}"

    if [[ "$GRAPHITE_EXCLUDE_LAZARUS" == 1 ]]; then
        full_prepare_packages
        if [[ "$GRAPHITE_PLAN_MODE" == --full-plan ]]; then
            log_info "$(menu_text 'Full package preview only; no shell, fonts or configurations will be changed.' 'Solo se simulan paquetes; no se cambiarán la shell, las fuentes ni las configuraciones.')"
        else
            log_info "$(menu_text 'Full mode includes user fonts (desktop profiles) and login shell setup.' 'El modo completo incluye fuentes del usuario (perfiles gráficos) y configuración de la shell de inicio.')"
            [[ -t 0 ]] || die "--full requires an interactive terminal."
        fi
    fi
    modules_show_plan || die "Package availability check failed."

    case "$GRAPHITE_PLAN_MODE" in
        --full-plan)
            section "$(menu_text 'Full dependency preview' 'Simulación de dependencias')"
            packages_dependency_phase 1 preview || die "Dependency preview failed."
            return 0
            ;;
        --full)
            section "$(menu_text 'Full dependency installation' 'Instalación de dependencias')"
            full_install_dependencies || die "Dependency phase failed or cancelled; configuration deployment not attempted."
            ;;
        --package-plan|--install-packages)
            section "$(menu_text 'Dependency installation plan' 'Plan de instalación de dependencias')"
            local dependency_mode=preview
            [[ "$GRAPHITE_PLAN_MODE" != --install-packages ]] || dependency_mode=install
            packages_dependency_phase "$GRAPHITE_WITH_OPTIONAL" "$dependency_mode" || die "Dependency phase failed or cancelled."
            return 0
            ;;
    esac

    local selected
    selected=$(IFS=,; printf '%s' "${GRAPHITE_SELECTED_MODULES[*]}")
    section "$(menu_text 'Configuration plan (currently installed applications)' 'Plan de configuración (aplicaciones instaladas)')"
    manifest_plan "$selected" || die "Configuration plan failed."
    if [[ "$GRAPHITE_PLAN_MODE" == --sandbox ]]; then
        section "Isolated configuration deployment"
        "$SCRIPT_DIR/scripts/test-deployment.sh" --modules "$selected" || die "Sandbox deployment failed."
    else
        section "$(menu_text 'Configuration preflight' 'Validación previa de configuración')"
        preflight_configs "$selected" || die "Configuration preflight failed."
        # Also validate both vendor destinations, which are not rows of manifest.tsv.
        local plan component src dst
        plan=$(transaction_plan "$selected") || die "Expanded plan failed."
        if [[ -n "$plan" ]]; then
            while IFS=$'\t' read -r component src dst; do
                [[ "$src" == vendor/* ]] || continue
                config_install_file "$src" "$dst" 644 || die "Vendor preflight failed."
            done <<< "$plan"
        fi
        if [[ "$GRAPHITE_PLAN_MODE" == --apply || "$GRAPHITE_PLAN_MODE" == --full ]]; then
            local logical package
            for logical in "${GRAPHITE_REQUIRED_PACKAGES[@]}"; do
                package=$(package_resolve "$logical")
                package_installed "$package" || die "Required package missing: $package (no packages installed by --apply)."
            done
            [[ -t 0 ]] || die "--apply requires an interactive terminal."
            if [[ "$GRAPHITE_PLAN_MODE" == --full ]]; then
                log_warning 'Package installation is finished; package changes are not rolled back with configurations.'
                log_warning 'Configuration files may be replaced. A snapshot will be retained.'
            else
                log_warning "Configuration files may be replaced. A snapshot will be retained. No packages will be installed."
            fi
            if [[ "$GRAPHITE_PLAN_MODE" == --full ]]; then
                section "$(menu_text 'Command compatibility plan' 'Plan de compatibilidad de comandos')"
                compatibility_plan || die "Unsafe compatibility destination."
            fi
            confirm "$(menu_text "Apply configurations to $HOME?" "¿Aplicar configuraciones en $HOME?")" || die "Cancelled."
            transaction_run "$selected" apply || die "Configuration deployment failed."
            if [[ "$GRAPHITE_PLAN_MODE" == --full ]]; then
                section "$(menu_text 'Command compatibility' 'Compatibilidad de comandos')"
                confirm "$(menu_text 'Create missing bat/fd compatibility links?' '¿Crear enlaces de compatibilidad bat/fd que falten?')" || die 'Compatibility phase cancelled; packages and configurations remain installed.'
                compatibility_apply || die 'Compatibility phase failed; packages and configurations remain installed. Retry --full after resolving the error.'
                section "$(menu_text 'Fonts and login shell' 'Fuentes y shell de inicio')"
                if [[ "$GRAPHITE_SELECTED_PROFILE" != server ]]; then
                    confirm "$(menu_text 'Install a Nerd Font if needed?' '¿Instalar una Nerd Font si es necesario?')" || die 'Font phase cancelled.'
                    fonts_install || die 'Font phase failed; earlier phases remain installed.'
                fi
                full_verify_environment || die 'Environment verification failed; login shell unchanged.'
                confirm "$(menu_text 'Set Zsh as your login shell?' '¿Establecer Zsh como shell de inicio?')" || die 'Shell phase cancelled.'
                shell_install || die 'Login shell phase failed; earlier phases remain installed.'
                full_completion_summary || die "Installation summary failed."
                log_success "$(menu_text 'Full environment phases completed.' 'Instalación del entorno completada.')"
            fi
        else
            log_success "No files or packages changed."
        fi
    fi
}

main() {
    if (( $# == 0 )) && [[ -t 0 && -t 1 ]]; then
        GRAPHITE_ACTION=menu
    else
        parse_arguments "$@"
    fi

    case "$GRAPHITE_ACTION" in

        menu)
            require_non_root
            [[ -t 0 && -t 1 ]] || die "Menu requires an interactive terminal."
            menu_show
            ;;

        help)
            show_help
            ;;

        version)
            printf '%s %s\n' \
                "$GRAPHITE_NAME" "$GRAPHITE_VERSION"
            ;;

        detect)
            require_non_root
            show_banner
            detect_system
            show_system_info

            printf '\n'
            log_success "System detection completed."
            ;;

        packages)
            initialize_system
            audit_packages
            ;;

        list-profiles)
            show_banner
            profiles_list
            ;;

        list-modules)
            show_banner
            modules_list
            ;;

        plan)
            installation_plan
            ;;

        *)
            die "Invalid action."
            ;;

    esac
}

main "$@"
