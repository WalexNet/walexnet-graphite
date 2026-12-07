#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$ROOT/lib/common.sh"
source "$ROOT/lib/packages.sh"
T=$(mktemp -d)
trap 'rm -rf -- "$T"' EXIT
export HOME="$T"
GRAPHITE_REQUIRED_PACKAGES=(python git)
GRAPHITE_OPTIONAL_PACKAGES=(bat python missing)
for backend in debian arch; do
    GRAPHITE_PACKAGE_BACKEND=$backend
    package_installed() { [[ "$1" == git ]]; }
    package_available() { [[ "$1" != missing ]]; }
    debian_package_simulate() { printf '%s\n' "$@" > "$T/preview"; }
    arch_package_simulate() { debian_package_simulate "$@"; }
    debian_package_install() { touch "$T/installed"; }
    arch_package_install() { debian_package_install "$@"; }
    expected=python; [[ "$backend" != debian ]] || expected=python3
    [[ $(packages_selected_missing 0) == "$expected" ]]
    [[ $(packages_selected_missing 1) == "$expected"$'\n'bat ]]
    packages_dependency_phase 0 preview
    [[ $(cat "$T/preview") == "$expected" ]]
    packages_dependency_phase 1 preview
    [[ $(cat "$T/preview") == "$expected"$'\n'bat ]]
    if packages_dependency_phase 1 install </dev/null; then exit 1; fi
    [[ ! -e "$T/installed" ]]
    GRAPHITE_REQUIRED_PACKAGES+=(missing)
    if packages_selected_missing 1; then exit 1; fi
    GRAPHITE_REQUIRED_PACKAGES=(python git)
    package_installed() { return 0; }
    packages_dependency_phase 1 install
    [[ ! -e "$T/installed" ]]
done
# Test actual adapter argument lists without executing package managers.
source "$ROOT/distros/arch.sh"
source "$ROOT/distros/debian.sh"
run_root() { printf '%s\n' "$*" > "$T/command"; }
arch_package_install vim
[[ $(cat "$T/command") == 'pacman -Syu --needed vim' ]]
debian_package_install vim
[[ $(cat "$T/command") == 'apt-get install --no-install-recommends --no-remove vim' ]]
printf 'All package tests passed.\n'
