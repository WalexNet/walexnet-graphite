#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$root/lib/common.sh"
source "$root/lib/full.sh"
source "$root/lib/manifest.sh"

# Stub package phase; never invoke a real package manager.
GRAPHITE_REQUIRED_PACKAGES=(zsh fzf)
phase_result=0
missing=''
phase_calls=0
packages_dependency_phase() {
    [[ "$*" == '1 install' ]] || return 1
    phase_calls=$((phase_calls+1))
    return "$phase_result"
}
package_resolve() { printf '%s\n' "$1"; }
package_installed() { [[ "$1" != "$missing" ]]; }
full_install_dependencies
[[ "$phase_calls" == 1 ]]
phase_result=1
if full_install_dependencies; then die 'Package failure was ignored'; fi
phase_result=0
missing=fzf
if full_install_dependencies; then die 'Missing required package was ignored'; fi

# Use an isolated manifest with a deliberately available Lazarus substitute.
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
GRAPHITE_ROOT=$fixture
mkdir -p "$fixture/configs"
printf 'desktop\tlazarus\tbash\tlazarus.xml\t.lazarus/userschemes/test.xml\t644\tready\n' > "$fixture/configs/manifest.tsv"
printf 'desktop\tgeany\tbash\tgeany.conf\t.config/geany/colorschemes/test.conf\t644\tready\n' >> "$fixture/configs/manifest.tsv"
touch "$fixture/configs/lazarus.xml" "$fixture/configs/geany.conf"
export DISPLAY=:99
plan=$(GRAPHITE_EXCLUDE_LAZARUS=1 manifest_plan desktop)
grep -q $'^excluded\tdesktop\tlazarus\t' <<< "$plan"
grep -q $'^candidate\tdesktop\tgeany\t' <<< "$plan"
plan=$(GRAPHITE_EXCLUDE_LAZARUS=0 manifest_plan desktop)
grep -q $'^candidate\tdesktop\tlazarus\t' <<< "$plan"
log_success 'Full engine unit tests passed (mock packages and isolated manifest).'
