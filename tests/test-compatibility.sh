#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$ROOT/lib/backup.sh"
log_error() { printf "%s\n" "$*" >&2; }
source "$ROOT/lib/compatibility.sh"
T=$(mktemp -d)
trap 'rm -rf -- "$T"' EXIT
export HOME="$T/home"
mkdir -p "$HOME/.local/bin" "$T/bin"
for cmd in batcat fdfind; do
    printf '#!/bin/sh\nexit 0\n' > "$T/bin/$cmd"
    chmod +x "$T/bin/$cmd"
done
plan() ( PATH="$HOME/.local/bin:$T/bin"; compatibility_plan; )
expected=$(printf 'bat\tlink\t%s/bin/batcat\nfd\tlink\t%s/bin/fdfind' "$T" "$T")
[[ $(plan) == "$expected" ]]
[[ ! -e "$HOME/.local/bin/bat" && ! -e "$HOME/.local/bin/fd" ]]
cp "$T/bin/batcat" "$T/bin/bat"
result=$(plan)
[[ "$result" == *$'bat\tnative\t'* ]]
ln -s /nonexistent "$HOME/.local/bin/fd"
result=$(plan)
[[ "$result" == *$'fd\tpreserve\t'* && -L "$HOME/.local/bin/fd" ]]
rm "$HOME/.local/bin/fd" "$T/bin/fdfind"
result=$(plan)
[[ "$result" == *$'fd\tmissing\t-'* ]]
rmdir "$HOME/.local/bin"
ln -s "$T/bin" "$HOME/.local/bin"
if plan >/dev/null 2>&1; then exit 1; fi
printf '[ OK ] Compatibility planner tests passed.\n'
