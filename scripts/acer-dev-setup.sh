#!/usr/bin/env bash
set -Eeuo pipefail
if (( EUID == 0 )); then echo 'Ejecuta como usuario normal, no como root.' >&2; exit 1; fi
command -v apt-get >/dev/null || { echo 'Se requiere APT'; exit 1; }
logdir="$HOME/.local/state/acer-setup"
mkdir -p "$logdir"
exec > >(tee -a "$logdir/dev-$(date +%Y%m%d-%H%M%S).log") 2>&1
trap 'echo "Error en línea $LINENO" >&2' ERR
sudo -v
sudo apt-get update
required=(fpc fpc-source lazarus python3 python3-venv python3-pip python3-dev python3-tk pipx build-essential gdb cmake git geany micro vim zsh tmux curl wget openssh-client openssh-server rsync kitty-terminfo)
optional=(conky-all fontconfig xz-utils gh starship eza bat fzf ripgrep fd-find zoxide btop htop inxi fastfetch nmap tcpdump tshark mtr-tiny dnsutils traceroute iperf3 ethtool netcat-openbsd socat whois postgresql-client mariadb-client sqlite3 jq tree unzip zip 7zip ncdu shellcheck aria2 nfs-common smbclient lsof strace smartmontools lm-sensors zsh-autosuggestions zsh-syntax-highlighting fonts-firacode git-delta meld geany-plugins python3-pyqt6 pkg-config libsqlite3-dev libpq-dev)
available=(); missing=()
for p in "${required[@]}"; do
  if LC_ALL=C apt-cache policy "$p" | grep -E 'Candidate: [^ (]' >/dev/null; then available+=("$p"); else echo "Paquete obligatorio no disponible: $p"; exit 1; fi
done
for p in "${optional[@]}"; do
  if LC_ALL=C apt-cache policy "$p" | grep -E 'Candidate: [^ (]' >/dev/null; then available+=("$p"); else missing+=("$p"); fi
done
printf 'Paquetes seleccionados: %s\n' "${available[*]}"
printf 'Opcionales no disponibles: %s\n' "${missing[*]:-ninguno}"
sudo apt-get install "${available[@]}"
mkdir -p "$HOME/.local/bin" "$HOME/proyectos"
for pair in 'batcat bat' 'fdfind fd'; do
  read -r source target <<< "$pair"
  if ! command -v "$target" >/dev/null && command -v "$source" >/dev/null && [[ ! -e "$HOME/.local/bin/$target" && ! -L "$HOME/.local/bin/$target" ]]; then
    ln -s "$(command -v "$source")" "$HOME/.local/bin/$target"
  fi
done
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
printf 'program prueba; begin writeln(42); end.\n' > "$work/prueba.pas"
(cd "$work" && fpc prueba.pas && [[ $(./prueba) == 42 ]])
python3 -m venv "$work/venv"
"$work/venv/bin/python" -c 'assert 6*7 == 42; print("Python OK")'
printf '#include <stdio.h>\nint main(void){puts("C OK");return 0;}\n' > "$work/prueba.c"
cc "$work/prueba.c" -o "$work/prueba-c"
"$work/prueba-c"
echo 'Versiones:'
fpc -iV; python3 --version; git --version; zsh --version
printf '\nInstalación finalizada. No se ha cambiado el shell ni el escritorio.\n'
printf 'Registro: %s\n' "$logdir"
