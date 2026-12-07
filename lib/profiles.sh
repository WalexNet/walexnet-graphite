#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite
# Copyright (C) 2026 WalexNET

profile_valid() {
    case "$1" in
        lightweight|workstation|server)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

profile_load() {
    local profile="$1"
    local profile_file

    profile_valid "$profile" ||
        die "Unknown profile: $profile"

    profile_file="$GRAPHITE_ROOT/profiles/$profile.conf"

    [[ -r "$profile_file" ]] ||
        die "Profile file not found: $profile_file"

    source "$profile_file"

    GRAPHITE_SELECTED_PROFILE="$profile"
}

profiles_list() {
    printf '%-18s %s\n' \
        "PROFILE" "DESCRIPTION"

    printf '%s\n' \
        '----------------------------------------------------------'

    local profile

    for profile in lightweight workstation server; do
        (
            profile_load "$profile"

            printf '%-18s %s\n' \
                "$PROFILE_NAME" \
                "$PROFILE_DESCRIPTION"
        )
    done
}

profile_show() {
    section "Selected profile"

    printf '%-24s %s\n' \
        "Profile:" "$PROFILE_NAME" \
        "Description:" "$PROFILE_DESCRIPTION" \
        "Modules:" "${PROFILE_MODULES[*]}" \
        "Graphical terminal:" "$PROFILE_TERMINAL"

    section "Optional system settings"

    printf '%-24s %s\n' \
        "ZRAM enabled:" "$PROFILE_ZRAM_ENABLED" \
        "ZRAM RAM percentage:" "$PROFILE_ZRAM_PERCENT%" \
        "ZRAM maximum:" "$PROFILE_ZRAM_MAX_MIB MiB" \
        "ZRAM compression:" "$PROFILE_ZRAM_ALGORITHM" \
        "Journal persistent:" "$PROFILE_JOURNAL_SYSTEM_MAX" \
        "Journal volatile:" "$PROFILE_JOURNAL_RUNTIME_MAX" \
        "Journal retention:" "$PROFILE_JOURNAL_RETENTION"

    log_info "System settings require explicit activation."
}
