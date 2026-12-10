#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$ROOT/lib/common.sh"
source "$ROOT/lib/backup.sh"
source "$ROOT/lib/compatibility.sh"
# Isolate this unit test from configuration transaction journals.
transaction_check_pending() { return 0; }
T=$(mktemp -d)
trap 'rm -rf -- "$T"' EXIT
export HOME="$T/home" XDG_STATE_HOME="$T/state"
mkdir -p "$HOME" "$T/bin"
# Use isolated PATH with required utilities and no native bat/fd.
for cmd in stat readlink mkdir ln rm rmdir flock; do
    ln -s "$(type -P "$cmd")" "$T/bin/$cmd"
done
for cmd in batcat fdfind; do
    printf '#!/bin/sh\nprintf "%%s\\n" "$1"\n' > "$T/bin/$cmd"
    chmod +x "$T/bin/$cmd"
done
(
    export PATH="$HOME/.local/bin:$T/bin"
    compatibility_apply
    [[ $(bat test) == test && $(fd test) == test ]]
    before=$(compatibility_status)
    [[ "$before" == *$'bat\tmanaged\t'* && "$before" == *$'fd\tmanaged\t'* ]]
    compatibility_apply
    [[ $(compatibility_status) == "$before" ]]
    # Interrupted operation: marker survives a missing public link.
    rm "$HOME/.local/bin/fd"
    [[ $(compatibility_status) == *$'fd\tpending-or-missing\t'* ]]
    compatibility_apply
    [[ $(compatibility_status) == "$before" ]]
    # A replacement link with the same target is still not ours.
    rm "$HOME/.local/bin/bat"
    ln -s "$T/bin/batcat" "$HOME/.local/bin/bat"
    if compatibility_remove; then exit 1; fi
    [[ -L "$HOME/.local/bin/bat" && -L "$HOME/.local/bin/fd" ]]
    rm "$HOME/.local/bin/bat"
    compatibility_remove
    [[ ! -L "$HOME/.local/bin/fd" && -z $(compatibility_status) ]]
    # Preexisting links are preserved and never registered.
    ln -s "$T/bin/batcat" "$HOME/.local/bin/bat"
    compatibility_apply
    compatibility_remove
    [[ -L "$HOME/.local/bin/bat" && ! -L "$HOME/.local/bin/fd" ]]
)
printf '[ OK ] Compatibility lifecycle tests passed.\n'
