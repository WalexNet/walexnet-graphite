#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
# This test asserts the English human-readable report.
export GRAPHITE_LANG=en
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$ROOT/lib/common.sh"
source "$ROOT/lib/packages.sh"
source "$ROOT/lib/modules.sh"
T=$(mktemp -d)
trap '/bin/rm -rf -- "$T"' EXIT
mkdir "$T/bin"
printf '#!/bin/sh\nexit 0\n' > "$T/bin/starship"
chmod +x "$T/bin/starship"
# Isolate executable lookup from host installations.
export PATH="$T/bin"
package_installed() { [[ "$1" == git ]]; }
package_available() { return 0; }
package_version() { printf "1.0\n"; }
GRAPHITE_REQUIRED_PACKAGES=(git)
GRAPHITE_OPTIONAL_PACKAGES=(starship fastfetch)
for backend in debian arch; do
    GRAPHITE_PACKAGE_BACKEND=$backend
    package_external starship
    ! package_external fastfetch
    ! package_external git
    [[ $(packages_selected_missing 0) == '' ]]
    [[ $(packages_selected_missing 1) == fastfetch ]]
    report=$(package_report starship fastfetch git)
    [[ "$report" == *external* && "$report" == *"$T/bin/starship"* ]]
    plan=$(modules_show_plan)
    [[ "$plan" =~ External\ executables:[[:space:]]+1 ]]
    [[ "$plan" =~ Available\ for\ installation:[[:space:]]+1 ]]
done
export PATH=/usr/bin:/bin
printf 'All external package tests passed.\n'
