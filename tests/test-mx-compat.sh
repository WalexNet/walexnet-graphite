#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$ROOT/lib/detect.sh"
source "$ROOT/lib/packages.sh"
T=$(mktemp -d)
trap 'rm -rf -- "$T"' EXIT
printf '%s\n' 'MX-25.3_Xfce_x64 Infinity September 20, 2026' > "$T/mx-version"
GRAPHITE_OS_ID=debian
GRAPHITE_OS_VERSION=13
detect_mx_identity "$T/mx-version"
[[ "$GRAPHITE_OS_ID" == mx && "$GRAPHITE_OS_VERSION" == 25.3 ]]
GRAPHITE_OS_ID=arch
detect_mx_identity "$T/mx-version"
[[ "$GRAPHITE_OS_ID" == arch ]]
GRAPHITE_OS_ID=debian
printf 'invalid\n' > "$T/mx-version"
detect_mx_identity "$T/mx-version"
[[ "$GRAPHITE_OS_ID" == debian ]]
GRAPHITE_PACKAGE_BACKEND=debian
package_installed() { [[ "$1" == bind9-dnsutils || "$1" == conky-std || "$1" == zram-tools ]]; }
package_available() { return 0; }
[[ $(package_resolve dns-tools) == bind9-dnsutils ]]
[[ $(package_resolve conky) == conky-std ]]
[[ $(package_resolve zram-generator) == zram-tools ]]
package_installed() { return 1; }
[[ $(package_resolve conky) == conky-all ]]
[[ $(package_resolve zram-generator) == systemd-zram-generator ]]
GRAPHITE_PACKAGE_BACKEND=arch
[[ $(package_resolve dns-tools) == bind ]]
[[ $(package_resolve conky) == conky ]]
[[ $(package_resolve zram-generator) == zram-generator ]]
grep -q $'desktop\tlazarus\tlazarus|lazarus-ide|startlazarus\t' "$ROOT/configs/manifest.tsv"
printf 'All MX compatibility tests passed.\n'
