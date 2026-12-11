#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$ROOT/lib/menu.sh"
[[ $(GRAPHITE_LANG=es_ES.UTF-8 menu_language) == es ]]
[[ $(GRAPHITE_LANG=en_US.UTF-8 menu_language) == en ]]
[[ $(GRAPHITE_LANG=es menu_text Hello Hola) == Hola ]]
[[ $(GRAPHITE_LANG=en menu_text Hello Hola) == Hello ]]
for pair in '1 full:workstation' '2 full:lightweight' '3 full:server' '4 plan:workstation' '5 plan:lightweight' '6 plan:server' '7 status' '8 uninstall' '0 exit'; do
    read -r choice expected <<< "$pair"
    [[ $(menu_choice "$choice") == "$expected" ]]
done
if menu_choice '$(touch bad)'; then exit 1; fi
show_banner() { :; }
menu_show <<< '0' >/dev/null
menu_show < /dev/null >/dev/null
section() { printf '%s\n' "$*"; }
shell_current() { printf '/bin/zsh\n'; }
fonts_plan() { printf 'existing\tJetBrainsMono Nerd Font Mono\n'; }
GRAPHITE_SELECTED_PROFILE=workstation
report=$(GRAPHITE_LANG=es full_completion_summary)
[[ "$report" == *'JetBrainsMono Nerd Font Mono'* && "$report" == *'Resumen de instalación'* ]]
GRAPHITE_SELECTED_PROFILE=server
report=$(GRAPHITE_LANG=en full_completion_summary)
[[ "$report" == *'Fonts: skipped (server)'* ]]
printf '[ OK ] Menu and summary tests passed.\n'

source "$ROOT/lib/common.sh"
source "$ROOT/lib/packages.sh"
source "$ROOT/lib/modules.sh"
GRAPHITE_PACKAGE_BACKEND=debian
package_installed() { return 0; }
package_version() { printf '1.0\n'; }
GRAPHITE_REQUIRED_PACKAGES=(git)
GRAPHITE_OPTIONAL_PACKAGES=()
report=$(GRAPHITE_LANG=es modules_show_plan)
[[ "$report" == *'Paquetes obligatorios'* && "$report" == *'instalado'* && "$report" == *'Resumen de instalación'* ]]
report=$(GRAPHITE_LANG=en modules_show_plan)
[[ "$report" == *'Required packages'* && "$report" == *'installed'* ]]
printf '[ OK ] Bilingual package report tests passed.\n'
