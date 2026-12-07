#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
[[ $EUID != 0 && -n ${DISPLAY:-} && -z ${SSH_CONNECTION:-} ]] || { echo 'Ejecuta como usuario normal desde Xfce'; exit 1; }
[[ ${1:-} == --apply ]] || { echo 'Uso: acer-desktop-tuning.sh --apply'; exit 2; }
base=${XDG_CONFIG_HOME:-$HOME/.config}
backup="$HOME/.local/share/acer-backups/graphite-$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$backup"
for f in "$HOME/.zshrc" "$base/zsh" "$base/starship.toml" "$base/conky" "$base/autostart" "$base/xfce4" "$base/fastfetch" "$base/geany" "$HOME/.lazarus" "$HOME/.local/share/backgrounds/acer-graphite.svg"; do
 [[ ! -e $f ]] || cp -a --parents "$f" "$backup"
done
for ch in xsettings xfwm4 xfce4-panel xfce4-desktop xfce4-terminal; do xfconf-query -c "$ch" -lv > "$backup/$ch.txt"; done
copy(){ install -D -m 600 "$root/$1" "$2"; }
setprop(){ xfconf-query -c "$1" -p "$2" -n -t "$3" -s "$4"; }
if ! fc-list : family | grep -Fx 'JetBrainsMono Nerd Font Mono' >/dev/null; then
 tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
 curl -fL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz -o "$tmp/font.tar.xz"
 mkdir -p "$HOME/.local/share/fonts/JetBrainsMono"
 tar -xJf "$tmp/font.tar.xz" -C "$HOME/.local/share/fonts/JetBrainsMono"
 fc-cache -f
fi
mkdir -p "$base/zsh"
[[ -d $base/zsh/zsh-transient-prompt ]] || git clone --depth 1 https://github.com/olets/zsh-transient-prompt.git "$base/zsh/zsh-transient-prompt"
copy configs/zsh/acer-graphite.zsh "$base/zsh/acer-graphite.zsh"
copy configs/starship/starship.toml "$base/starship.toml"
copy configs/fastfetch/config.jsonc "$base/fastfetch/config.jsonc"
copy configs/conky/acer-graphite.conf "$base/conky/acer-graphite.conf"
copy configs/lazarus/AcerGraphite.xml "$HOME/.lazarus/userschemes/AcerGraphite.xml"
copy configs/geany/acer-graphite.conf "$base/geany/colorschemes/acer-graphite.conf"
line='[[ ! -r ${XDG_CONFIG_HOME:-$HOME/.config}/zsh/acer-graphite.zsh ]] || source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/acer-graphite.zsh"'
touch "$HOME/.zshrc"; grep -Fxq "$line" "$HOME/.zshrc" || printf '\n%s\n' "$line" >> "$HOME/.zshrc"
setprop xsettings /Net/ThemeName string mx-matcha-dark
setprop xsettings /Net/IconThemeName string Papirus-Dark
setprop xsettings /Gtk/CursorThemeName string DMZ-White
setprop xsettings /Gtk/FontName string 'Noto Sans 10'
setprop xfwm4 /general/theme string mx-matcha-dark
setprop xfwm4 /general/use_compositing bool false
wall="$HOME/.local/share/backgrounds/acer-graphite.svg"; copy assets/acer-graphite.svg "$wall"
setprop xfce4-desktop /backdrop/screen0/monitorLVDS-1/workspace0/last-image string "$wall"
setprop xfce4-desktop /desktop-icons/style int 0
setprop xfce4-panel /panels/panel-1/mode int 0
setprop xfce4-panel /panels/panel-1/position string 'p=6;x=0;y=0'
setprop xfce4-panel /panels/panel-1/size int 30
# Reorder only if the existing MX panel has exactly the original plugin IDs.
if xfconf-query -c xfce4-panel -p /plugins/plugin-20 | grep -qx whiskermenu && xfconf-query -c xfce4-panel -p /plugins/plugin-2 | grep -qx docklike; then
 current=$(xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids | grep -E '^[0-9]+$' | sort -n | paste -sd, -)
 if [[ $current == 1,2,4,5,6,7,9,15,20 ]]; then
 args=(); for id in 20 2 4 15 6 5 7 1 9; do args+=(-t int -s "$id"); done
 xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids --force-array "${args[@]}"
 setprop xfce4-panel /plugins/plugin-4/rows int 1
 setprop xfce4-panel /plugins/plugin-20/button-title string Aplicaciones
 fi
fi
ch=xfce4-terminal
setprop "$ch" /font-name string 'JetBrainsMono Nerd Font Mono Regular 11'
setprop "$ch" /font-use-system bool false
setprop "$ch" /background-mode string TERMINAL_BACKGROUND_SOLID
setprop "$ch" /color-use-theme bool false
setprop "$ch" /color-background string '#171b22'
setprop "$ch" /color-foreground string '#d8dee9'
setprop "$ch" /color-cursor-use-default bool false
setprop "$ch" /color-cursor string '#45c4b0'
setprop "$ch" /color-palette string '#171b22;#ff7043;#45c4b0;#e5c07b;#648ba4;#b48ead;#56b6c2;#d8dee9;#52616d;#ff9271;#72dfcb;#f0d399;#8aacc4;#c8a9d0;#80d4de;#ffffff'
mkdir -p "$base/autostart"
printf '%s\n' '[Desktop Entry]' Type=Application 'Name=Acer Graphite Monitor' "Exec=conky -p 5 -c \"$base/conky/acer-graphite.conf\"" 'OnlyShowIn=XFCE;' Terminal=false StartupNotify=false Hidden=false > "$base/autostart/conky.desktop"
zsh -n "$base/zsh/acer-graphite.zsh"
echo "Copias: $backup. Cierra sesión y vuelve a entrar. Selecciona los temas en Lazarus y Geany."
