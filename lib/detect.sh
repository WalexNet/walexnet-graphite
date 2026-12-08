#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite
# Copyright (C) 2026 WalexNET
#
# System detection library

detect_mx_identity() {
    local release
    [[ "$GRAPHITE_OS_ID" == debian || "$GRAPHITE_OS_ID" == mx || "$GRAPHITE_OS_ID" == mxlinux ]] || return 0
    [[ -r "$1" ]] || return 0
    IFS= read -r release < "$1" || [[ -n "$release" ]] || return 0
    if [[ "$release" =~ ^MX-([0-9]+([.][0-9]+)*)(_|[[:space:]]|$) ]]; then
        GRAPHITE_OS_ID=mx
        GRAPHITE_OS_VERSION=${BASH_REMATCH[1]}
        GRAPHITE_OS_NAME="MX Linux $GRAPHITE_OS_VERSION"
    fi
    return 0
}

detect_os() {
    [[ -r /etc/os-release ]] ||
        die "Cannot detect Linux distribution."

    local ID=""
    local ID_LIKE=""
    local NAME=""
    local PRETTY_NAME=""
    local VERSION_ID=""

    source /etc/os-release

    GRAPHITE_OS_ID="${ID:-unknown}"
    GRAPHITE_OS_NAME="${PRETTY_NAME:-${NAME:-Linux}}"
    GRAPHITE_OS_VERSION="${VERSION_ID:-unknown}"
    detect_mx_identity /etc/mx-version
    GRAPHITE_OS_FAMILY="unknown"

    case "$GRAPHITE_OS_ID" in
        debian|ubuntu|linuxmint|mx|mxlinux)
            GRAPHITE_OS_FAMILY="debian"
            ;;
        arch|manjaro|endeavouros|cachyos)
            GRAPHITE_OS_FAMILY="arch"
            ;;
        *)
            case " ${ID_LIKE:-} " in
                *" debian "*|*" ubuntu "*)
                    GRAPHITE_OS_FAMILY="debian"
                    ;;
                *" arch "*)
                    GRAPHITE_OS_FAMILY="arch"
                    ;;
            esac
            ;;
    esac
}

detect_package_manager() {
    GRAPHITE_PACKAGE_MANAGER="unknown"

    case "$GRAPHITE_OS_FAMILY" in
        debian)
            command_exists apt-get &&
                GRAPHITE_PACKAGE_MANAGER="apt"
            ;;
        arch)
            command_exists pacman &&
                GRAPHITE_PACKAGE_MANAGER="pacman"
            ;;
    esac

    return 0
}

detect_kernel() {
    GRAPHITE_KERNEL="$(uname -r)"
    GRAPHITE_ARCH="$(uname -m)"
    GRAPHITE_KERNEL_MODULES="missing"

    if [[ -d "/lib/modules/$GRAPHITE_KERNEL" ]]; then
        GRAPHITE_KERNEL_MODULES="available"
    fi
}

detect_hardware() {
    GRAPHITE_HOSTNAME="$(uname -n)"

    GRAPHITE_CPU="$(
        LC_ALL=C lscpu 2>/dev/null |
            awk -F: '/^Model name:/ {
                sub(/^[[:space:]]+/, "", $2)
                print $2
                exit
            }'
    )"

    GRAPHITE_CPU="${GRAPHITE_CPU:-unknown}"

    GRAPHITE_CPU_THREADS="$(nproc)"

    GRAPHITE_RAM_MIB="$(
        awk '/^MemTotal:/ {
            printf "%d", $2 / 1024
        }' /proc/meminfo
    )"

    GRAPHITE_RAM_GIB="$(
        awk '/^MemTotal:/ {
            printf "%.1f", $2 / 1048576
        }' /proc/meminfo
    )"
}

detect_desktop() {
    GRAPHITE_DESKTOP="${XDG_CURRENT_DESKTOP:-unknown}"
    GRAPHITE_SESSION="${XDG_SESSION_TYPE:-unknown}"
    GRAPHITE_DISPLAY_MANAGER="unknown"
    GRAPHITE_GRAPHICAL_SESSION="no"

    if [[ -n "${DISPLAY:-}" ||
          -n "${WAYLAND_DISPLAY:-}" ]]; then
        GRAPHITE_GRAPHICAL_SESSION="yes"
    fi

    if [[ -L /etc/systemd/system/display-manager.service ]]; then
        GRAPHITE_DISPLAY_MANAGER="$(
            basename "$(
                readlink -f \
                    /etc/systemd/system/display-manager.service
            )"
        )"
    fi
}

detect_dms() {
    GRAPHITE_DMS="not-detected"

    if command_exists dms; then
        GRAPHITE_DMS="installed"
    fi

    if command_exists pgrep &&
        pgrep -u "$UID" -x dms >/dev/null 2>&1; then
        GRAPHITE_DMS="running"
    fi

    return 0
}

detect_init() {
    GRAPHITE_INIT="unknown"

    if [[ -r /proc/1/comm ]]; then
        GRAPHITE_INIT="$(cat /proc/1/comm)"
    fi
}

detect_storage() {
    GRAPHITE_ROOT_FS="unknown"
    GRAPHITE_HOME_FS="unknown"
    GRAPHITE_ROOT_SOURCE="unknown"
    GRAPHITE_HOME_SOURCE="unknown"

    if command_exists findmnt; then
        GRAPHITE_ROOT_FS="$(
            findmnt -n -o FSTYPE --target / ||
                printf 'unknown'
        )"

        GRAPHITE_HOME_FS="$(
            findmnt -n -o FSTYPE --target "$HOME" ||
                printf 'unknown'
        )"

        GRAPHITE_ROOT_SOURCE="$(
            findmnt -n -o SOURCE --target / ||
                printf 'unknown'
        )"

        GRAPHITE_HOME_SOURCE="$(
            findmnt -n -o SOURCE --target "$HOME" ||
                printf 'unknown'
        )"
    fi
}

detect_swap() {
    GRAPHITE_SWAP_MIB="$(
        awk '/^SwapTotal:/ {
            printf "%d", $2 / 1024
        }' /proc/meminfo
    )"

    GRAPHITE_ZRAM="inactive"

    if awk 'NR > 1 && $1 ~ /^\/dev\/zram/ {
        found = 1
    }
    END {
        exit !found
    }' /proc/swaps; then
        GRAPHITE_ZRAM="active"
    fi

    return 0
}

recommend_profile() {
    if [[ "$GRAPHITE_GRAPHICAL_SESSION" != "yes" ]]; then
        GRAPHITE_PROFILE="server"

    elif (( GRAPHITE_RAM_MIB <= 8192 )); then
        GRAPHITE_PROFILE="lightweight"

    else
        GRAPHITE_PROFILE="workstation"
    fi
}

detect_system() {
    detect_os
    detect_package_manager
    detect_kernel
    detect_hardware
    detect_desktop
    detect_dms
    detect_init
    detect_storage
    detect_swap
    recommend_profile
}

show_system_info() {
    section "Operating system"

    printf '%-24s %s\n' \
        "Distribution:" "$GRAPHITE_OS_NAME" \
        "Distribution ID:" "$GRAPHITE_OS_ID" \
        "Family:" "$GRAPHITE_OS_FAMILY" \
        "Package manager:" "$GRAPHITE_PACKAGE_MANAGER" \
        "Architecture:" "$GRAPHITE_ARCH" \
        "Kernel:" "$GRAPHITE_KERNEL" \
        "Kernel modules:" "$GRAPHITE_KERNEL_MODULES" \
        "Init system:" "$GRAPHITE_INIT"

    section "Hardware"

    printf '%-24s %s\n' \
        "Hostname:" "$GRAPHITE_HOSTNAME" \
        "Processor:" "$GRAPHITE_CPU" \
        "CPU threads:" "$GRAPHITE_CPU_THREADS" \
        "Usable RAM:" "$GRAPHITE_RAM_GIB GiB" \
        "Swap:" "$GRAPHITE_SWAP_MIB MiB" \
        "ZRAM:" "$GRAPHITE_ZRAM"

    section "Desktop environment"

    printf '%-24s %s\n' \
        "Desktop:" "$GRAPHITE_DESKTOP" \
        "Session:" "$GRAPHITE_SESSION" \
        "Display manager:" "$GRAPHITE_DISPLAY_MANAGER" \
        "Graphical session:" "$GRAPHITE_GRAPHICAL_SESSION" \
        "DMS:" "$GRAPHITE_DMS"

    section "Storage"

    printf '%-24s %s\n' \
        "Root filesystem:" "$GRAPHITE_ROOT_FS" \
        "Root source:" "$GRAPHITE_ROOT_SOURCE" \
        "Home filesystem:" "$GRAPHITE_HOME_FS" \
        "Home source:" "$GRAPHITE_HOME_SOURCE"

    section "Graphite recommendation"

    printf '%-24s %s\n' \
        "Recommended profile:" "$GRAPHITE_PROFILE"

    if [[ "$GRAPHITE_OS_FAMILY" == "unknown" ]]; then
        log_warning "Distribution not supported."
    fi

    if [[ "$GRAPHITE_PACKAGE_MANAGER" == "unknown" ]]; then
        log_warning "Supported package manager not found."
    fi

    if [[ "$GRAPHITE_KERNEL_MODULES" == "missing" ]]; then
        log_warning "Modules for the running kernel not found."
        log_warning "A system reboot may be required."
    fi

    if [[ "$GRAPHITE_DMS" != "not-detected" ]]; then
        log_info "DMS configuration will remain untouched."
    fi
}
