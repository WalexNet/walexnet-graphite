#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup shell; do source "$ROOT/lib/$lib.sh"; done
T=$(mktemp -d)
trap 'rm -rf -- "$T"' EXIT
export HOME="$T/home" XDG_STATE_HOME="$T/state"
mkdir -p "$HOME"
# Mock account operations: never change the real login shell.
require_non_root() { :; }
transaction_check_pending() { :; }
shell_current() { cat "$T/current"; }
shell_target() { printf '/bin/sh\n'; }
chsh() { [[ "$1" == -s && ${FAIL_CHSH:-0} == 0 ]] || return 1; printf '%s\n' "$2" > "$T/current"; }
printf '/bin/bash\n' > "$T/current"
if FAIL_CHSH=1 shell_install; then exit 1; fi
[[ $(shell_current) == /bin/bash && -n $(shell_status) ]]
shell_install
[[ $(shell_current) == /bin/sh ]]
shell_install
printf '/bin/dash\n' > "$T/current"
if shell_remove; then exit 1; fi
[[ $(shell_current) == /bin/dash ]]
printf '/bin/sh\n' > "$T/current"
shell_remove
[[ $(shell_current) == /bin/bash && -z $(shell_status) ]]
printf '[ OK ] Login shell lifecycle tests passed.\n'
