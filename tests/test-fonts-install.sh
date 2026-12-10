#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
for lib in common backup fonts; do source "$ROOT/lib/$lib.sh"; done
T=$(mktemp -d)
trap 'rm -rf -- "$T"' EXIT
export HOME="$T/home" XDG_DATA_HOME="$T/home/.local/share" XDG_STATE_HOME="$T/state"
mkdir -p "$HOME" "$T/source"
# Test only the isolated installer logic, not the live download or font parser.
require_non_root() { :; }
require_command() { :; }
transaction_check_pending() { :; }
base="$HOME/.local/share/fonts"
dest="$base/walexnet-graphite-jetbrainsmono-3.4.0"
fonts_plan() {
    if [[ -d "$HOME/.local/share/fonts/walexnet-graphite-jetbrainsmono-3.4.0" ]]; then printf 'existing\tJetBrainsMono Nerd Font Mono\n'; else printf 'install\tJetBrainsMono Nerd Font Mono\n'; fi
}
fonts_fetch() { cp "$T/fixture.tar.xz" "$1"; }
fc-scan() { printf 'JetBrainsMono Nerd Font Mono\n'; }
fc-cache() { :; }
for style in Regular Bold Italic BoldItalic; do printf 'mock font\n' > "$T/source/JetBrainsMonoNerdFontMono-$style.ttf"; done
printf 'mock license\n' > "$T/source/OFL.txt"
(cd "$T/source" && tar -cJf "$T/fixture.tar.xz" -- *.ttf OFL.txt)
GRAPHITE_SELECTED_PROFILE=server fonts_install
[[ ! -e "$base" ]]
if (fonts_fetch() { return 1; }; fonts_install); then exit 1; fi
[[ ! -e "$dest" ]]
mkdir -p "$base"; ln -s "$T/source" "$dest"
if (fonts_plan() { printf 'install\tJetBrainsMono Nerd Font Mono\n'; }; fonts_install); then exit 1; fi
[[ -L "$dest" ]]; rm "$dest"
fonts_install
(cd "$dest" && sha256sum --check --strict SHA256SUMS)
[[ $(find "$dest" -maxdepth 1 -type f | wc -l) == 6 ]]
fonts_install
[[ $(find "$base" -mindepth 1 -maxdepth 1 | wc -l) == 1 ]]
[[ -n $(fonts_status) ]]
printf 'modified' >> "$dest/OFL.txt"
if fonts_remove; then exit 1; fi
[[ -f "$dest/OFL.txt" ]]
cp "$T/source/OFL.txt" "$dest/OFL.txt"
fonts_remove
[[ ! -e "$dest" && -z $(fonts_status) ]]
printf '[ OK ] Font installation and removal tests passed.\n'
