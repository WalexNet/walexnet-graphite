#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
(( EUID != 0 )) || exit 1
if [[ ${1:-} != --isolated ]]; then
    exec env -i PATH="$PATH" LANG=C.UTF-8 TERM=xterm /bin/bash "$0" --isolated
fi
for cmd in vim script; do command -v "$cmd" >/dev/null || { echo "SKIP: $cmd unavailable"; exit 0; }; done
for lib in common backup config manifest actions preflight transaction; do source "$ROOT/lib/$lib.sh"; done
T=$(mktemp -d /tmp/graphite-cli-XXXXXX)
trap 'rm -rf -- "$T"' EXIT
export HOME="$T/home" XDG_STATE_HOME="$T/state" XDG_CONFIG_HOME="$T/home/.config" XDG_DATA_HOME="$T/home/.local/share" XDG_CACHE_HOME="$T/cache" ZDOTDIR="$T/home"
mkdir -p "$HOME"; cd "$ROOT"
printf 'original\n' > "$HOME/.vimrc"; chmod 600 "$HOME/.vimrc"
GRAPHITE_SANDBOX="$T" transaction_run editors
before=$(registry_index)
[[ -n "$before" ]]
./uninstall.sh --modules editors --dry-run
if ./uninstall.sh --modules editors --apply </dev/null; then exit 1; fi
if printf 'n\n' | script -qec './uninstall.sh --modules editors --apply' /dev/null; then exit 1; fi
[[ $(registry_index) == "$before" ]]
printf 'personal\n' >> "$HOME/.vimrc"
if printf 'y\n' | script -qec './uninstall.sh --modules editors --apply' /dev/null; then exit 1; fi
[[ $(registry_index) == "$before" ]]
cp -- "$ROOT/configs/vim/vimrc" "$HOME/.vimrc"
printf 'y\n' | script -qec './uninstall.sh --modules editors --apply' /dev/null
[[ $(cat "$HOME/.vimrc") == original && $(stat -c %a "$HOME/.vimrc") == 600 && -z $(registry_index) ]]
journals=$(registry_journals); id=${journals##*$'\t'}
./scripts/undo-uninstall.sh --snapshot "$id" --dry-run
if ./scripts/undo-uninstall.sh --snapshot "$id" --apply </dev/null; then exit 1; fi
printf 'y\n' | script -qec "./scripts/undo-uninstall.sh --snapshot $id --apply" /dev/null
cmp "$ROOT/configs/vim/vimrc" "$HOME/.vimrc"
[[ -n $(registry_index) ]]
printf 'All public uninstall CLI checks passed.\n'
