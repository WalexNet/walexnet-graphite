# Optimización

ZRAM lz4, 50% RAM, prioridad 100; swap de disco conservada. swappiness=100 y page-cluster=0. Journal: máximo 64 MiB persistente, 32 MiB temporal, 8 MiB por archivo, retención máxima 14 días. Raíz ext4 noatime,lazytime ya configurada; no desactivar el journal.

La limpieza original eliminó LibreOffice, Thunderbird, Strawberry, Foliate, Transmission, juegos, ModemManager, herramientas de invitado virtual y servidor NFS. Se conservaron mx-apps, Samba y cliente NFS. No se automatiza la purga: revisar primero `apt-get -s purge ...` y `apt-get -s autoremove` y no eliminar metapaquetes ni aplicaciones de CD/DVD o webcam.

Se deshabilitaron servicios Samba, speech-dispatcher, chrony-wait, Bluetooth (blueman-mechanism enmascarado), CUPS/cups-browsed (enmascarados), hardinfo2. Revisar necesidad antes de repetir: afectan impresión, Bluetooth y uso compartido. No deshabilitar NetworkManager, SSH, UFW ni SMART. No se confirmó deshabilitar lvm2-monitor o systemd-networkd. La versión consolidada no automatiza estos cambios de servicios.

Comprobaciones: `systemctl --failed`, `systemd-analyze`, `free -h`, `swapon --show`, `sudo apt-get check`, `sudo dpkg --audit`. Arranque observado de 64 a 52,5 segundos; RAM gráfica con terminal ~805–843 MiB. Son mediciones puntuales, no garantías.

Para revertir memoria y journal, restaurar copias de los archivos afectados (o retirar los nuevos si no existían), recargar sysctl y reiniciar. No detener swap bajo presión de memoria.
