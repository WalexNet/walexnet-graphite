#!/usr/bin/env bash
set -euo pipefail
[[ $EUID != 0 ]] || { echo 'Ejecuta como usuario normal'; exit 1; }
[[ ${1:-} == --apply ]] || { echo 'Uso: acer-system-tuning.sh --apply (revisa docs/OPTIMIZATION.md)'; exit 2; }
sudo -v
backup="/var/backups/acer-graphite-$(date +%Y%m%d-%H%M%S)"
sudo mkdir -p "$backup"
for f in /etc/default/zramswap /etc/sysctl.d/99-acer-memory.conf /etc/systemd/journald.conf.d/99-acer.conf; do
 if [[ -f $f ]]; then sudo cp -a --parents "$f" "$backup"; fi
done
sudo apt-get install zram-tools
printf '%s\n' ALGO=lz4 PERCENT=50 PRIORITY=100 | sudo tee /etc/default/zramswap >/dev/null
sudo systemctl unmask zramswap.service
sudo systemctl enable --now zramswap.service
printf '%s\n' vm.swappiness=100 vm.page-cluster=0 | sudo tee /etc/sysctl.d/99-acer-memory.conf >/dev/null
sudo sysctl -p /etc/sysctl.d/99-acer-memory.conf
sudo mkdir -p /etc/systemd/journald.conf.d
printf '%s\n' '[Journal]' SystemMaxUse=64M RuntimeMaxUse=32M SystemMaxFileSize=8M MaxRetentionSec=14day Compress=yes | sudo tee /etc/systemd/journald.conf.d/99-acer.conf >/dev/null
sudo systemctl restart systemd-journald
swapon --show; free -h; echo "Copias: $backup. Reinicia para aplicar cambios de ZRAM si ya estaba activo."
