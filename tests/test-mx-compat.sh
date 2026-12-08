#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# WalexNET Graphite - Debian and MX Linux compatibility tests

set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)

source "$ROOT/lib/detect.sh"
source "$ROOT/lib/packages.sh"

T=$(mktemp -d)
trap 'rm -rf -- "$T"' EXIT

# MX Linux distribution detection

printf '%s\n' \
    'MX-25.3_Xfce_x64 Infinity September 20, 2026' \
    > "$T/mx-version"

GRAPHITE_OS_ID=debian
GRAPHITE_OS_VERSION=13

detect_mx_identity "$T/mx-version"

[[ "$GRAPHITE_OS_ID" == mx ]]
[[ "$GRAPHITE_OS_VERSION" == 25.3 ]]
[[ "$GRAPHITE_OS_NAME" == "MX Linux 25.3" ]]

# Do not override Arch Linux identity.

GRAPHITE_OS_ID=arch

detect_mx_identity "$T/mx-version"

[[ "$GRAPHITE_OS_ID" == arch ]]

# Ignore invalid MX release files.

GRAPHITE_OS_ID=debian

printf 'invalid\n' > "$T/mx-version"

detect_mx_identity "$T/mx-version"

[[ "$GRAPHITE_OS_ID" == debian ]]

# Debian package resolution

GRAPHITE_PACKAGE_BACKEND=debian

package_installed() {
    [[ "$1" == bind9-dnsutils || "$1" == conky-std ]]
}

package_available() {
    return 0
}

[[ $(package_resolve dns-tools) == bind9-dnsutils ]]
[[ $(package_resolve conky) == conky-std ]]

# Prefer available packages when none is installed.

package_installed() {
    return 1
}

[[ $(package_resolve dns-tools) == bind9-dnsutils ]]
[[ $(package_resolve conky) == conky-all ]]

# Select available alternatives.

package_available() {
    [[ "$1" == dnsutils || "$1" == conky-std ]]
}

[[ $(package_resolve dns-tools) == dnsutils ]]
[[ $(package_resolve conky) == conky-std ]]

# Arch Linux package resolution

GRAPHITE_PACKAGE_BACKEND=arch

[[ $(package_resolve dns-tools) == bind ]]
[[ $(package_resolve conky) == conky ]]

# Lazarus executable compatibility

grep -q \
    $'desktop\tlazarus\tlazarus|lazarus-ide|startlazarus\t' \
    "$ROOT/configs/manifest.tsv"

printf 'All MX compatibility tests passed.\n'
