# Instalación

MX Linux 25.3 Xfce x86_64, arranque systemd, MBR, ext4 en una partición, swap de disco 2 GiB. No ejecutar los scripts en Haiku ni en otros equipos sin revisar. Instalar desde una sesión local, mantener alimentación conectada.

El script de desarrollo instala paquetes mediante APT y valida compilación C, Pascal y Python. Durante la instalación de tshark decidir si se permite captura no privilegiada; si se habilita, añadir solo usuarios autorizados al grupo wireshark y volver a iniciar sesión. No habilitar iperf3 como servicio si no es necesario.

SSH: comprobar `systemctl status ssh` e `infocmp xterm-kitty`. Si UFW está activo, permitir puerto 22 solo desde la subred local de confianza (ajustar la red): `sudo ufw allow from 192.0.2.0/24 to any port 22 proto tcp`. No abrir el puerto al exterior. Para adoptar Zsh: `chsh -s /usr/bin/zsh`, cerrar sesión y volver a entrar.

El script gráfico usa el monitor LVDS-1 y el panel 1 del Acer; revisar ambos si se usa otro equipo. Cerrar los IDE antes. Seleccionar AcerGraphite en Lazarus y Acer Graphite en Geany manualmente.
