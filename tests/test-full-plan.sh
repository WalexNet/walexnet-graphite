#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$root/lib/common.sh"
source "$root/lib/packages.sh"
source "$root/lib/profiles.sh"
source "$root/lib/modules.sh"
source "$root/lib/full.sh"
package_installed() { return 1; }
package_available() { return 0; }
contains() { local needle=$1 item; shift; for item in "$@"; do [[ "$item" != "$needle" ]] || return 0; done; return 1; }
for backend in debian arch; do
    GRAPHITE_PACKAGE_BACKEND=$backend
    for profile in workstation lightweight server; do
        GRAPHITE_PROFILE=$profile
        GRAPHITE_SELECTED_PROFILE=''
        GRAPHITE_REQUESTED_MODULES=()
        full_prepare_selection
        [[ "$GRAPHITE_SELECTED_PROFILE" == "$profile" ]]
        profile_load "$profile"
        modules_collect "${PROFILE_MODULES[@]}" "${GRAPHITE_REQUESTED_MODULES[@]}"
        full_prepare_packages
        all=("${GRAPHITE_REQUIRED_PACKAGES[@]}" "${GRAPHITE_OPTIONAL_PACKAGES[@]}")
        for item in zsh starship bat fd micro ssh-client; do
            contains "$item" "${all[@]}" || die "Missing $item in $profile/$backend"
        done
        for item in fpc lazarus; do
            if contains "$item" "${all[@]}"; then die "Unexpected $item"; fi
        done
        if [[ "$profile" == server ]]; then
            ! contains fontconfig "${all[@]}" || die "Unexpected fontconfig"
        else
            contains fontconfig "${GRAPHITE_REQUIRED_PACKAGES[@]}" || die "Missing fontconfig"
            contains xz-utils "${GRAPHITE_REQUIRED_PACKAGES[@]}" || die "Missing xz-utils"
        fi
        case "$profile" in
            workstation) contains kitty "${all[@]}"; contains geany "${all[@]}" ;;
            lightweight) contains xfce4-terminal "${all[@]}"; contains geany "${all[@]}" ;;
            server) for item in kitty xfce4-terminal geany conky; do
                if contains "$item" "${all[@]}"; then die "Unexpected graphical package: $item"; fi
            done ;;
        esac
        case "$backend" in
            debian) [[ $(package_resolve fd) == fd-find ]] ;;
            arch) [[ $(package_resolve fd) == fd ]] ;;
        esac
    done
done
# Explicit extra modules are rejected to keep the preview profile-based.
GRAPHITE_REQUESTED_MODULES=(desktop)
if full_prepare_selection; then die 'Unexpected custom modules accepted'; fi
log_success 'Full package selection tests passed.'
