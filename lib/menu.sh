#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Interactive entry point. Merely displaying the menu never changes the system.
menu_language() {
    case "${GRAPHITE_LANG:-${LC_ALL:-${LC_MESSAGES:-${LANG:-en}}}}" in
        es|es_*|es-*) printf 'es\n' ;;
        *) printf 'en\n' ;;
    esac
}

menu_text() {
    if [[ $(menu_language) == es ]]; then printf '%s\n' "$2"; else printf '%s\n' "$1"; fi
}

# Return a fixed action, never evaluate user input as code.
menu_choice() {
    case "$1" in
        1) printf 'full:workstation\n' ;;
        2) printf 'full:lightweight\n' ;;
        3) printf 'full:server\n' ;;
        4) printf 'plan:workstation\n' ;;
        5) printf 'plan:lightweight\n' ;;
        6) printf 'plan:server\n' ;;
        7) printf 'status\n' ;;
        8) printf 'uninstall\n' ;;
        0) printf 'exit\n' ;;
        *) return 1 ;;
    esac
}

menu_show() {
    local choice action
    while :; do
        show_banner
        menu_text '1. Complete desktop installation' '1. Instalación completa de escritorio'
        menu_text '2. Lightweight installation' '2. Instalación ligera'
        menu_text '3. Server installation' '3. Instalación para servidores'
        menu_text '4. Preview desktop installation' '4. Simular instalación de escritorio'
        menu_text '5. Preview lightweight installation' '5. Simular instalación ligera'
        menu_text '6. Preview server installation' '6. Simular instalación para servidores'
        menu_text '7. Installation status' '7. Estado de instalación'
        menu_text '8. Uninstall managed configuration' '8. Desinstalar configuración gestionada'
        menu_text '0. Exit' '0. Salir'
        printf '\n%s ' "$(menu_text 'Select an option:' 'Selecciona una opción:')"
        read -r choice || return 0
        if action=$(menu_choice "$choice"); then
            case "$action" in
                full:*) "$SCRIPT_DIR/install.sh" --profile "${action#*:}" --full; return $? ;;
                plan:*) "$SCRIPT_DIR/install.sh" --profile "${action#*:}" --full-plan; return $? ;;
                status) "$SCRIPT_DIR/uninstall.sh" --status; return $? ;;
                uninstall) "$SCRIPT_DIR/uninstall.sh" --apply; return $? ;;
                exit) return 0 ;;
            esac
        fi
        menu_text 'Invalid option.' 'Opción no válida.'
    done
}

full_completion_summary() {
    section "$(menu_text 'Installation summary' 'Resumen de instalación')"
    printf '%s: %s\n' "$(menu_text 'Profile' 'Perfil')" "$GRAPHITE_SELECTED_PROFILE"
    printf '%s: %s\n' "$(menu_text 'Login shell' 'Shell de inicio')" "$(shell_current)"
    if [[ "$GRAPHITE_SELECTED_PROFILE" == server ]]; then
        menu_text 'Fonts: skipped (server)' 'Fuentes: omitidas (servidor)'
    else
        local plan
        plan=$(fonts_plan) || return 1
        printf '%s: %s\n' "$(menu_text 'Font' 'Fuente')" "${plan#*$'\t'}"
    fi
    menu_text 'Free Pascal and Lazarus: excluded.' 'Free Pascal y Lazarus: excluidos.'
    printf '\n'
    printf '%s\n' "$(menu_text 'IMPORTANT: log out of your desktop or SSH session completely and log back in to activate Zsh and its shortcuts.' 'IMPORTANTE: cierra completamente la sesión gráfica o SSH y vuelve a entrar para activar Zsh y sus atajos.')"
    if [[ "$GRAPHITE_SELECTED_PROFILE" != server ]]; then
        menu_text 'If icons are missing, select the font shown above in your terminal preferences.' 'Si faltan iconos, selecciona la fuente indicada arriba en las preferencias del terminal.'
    fi
}
