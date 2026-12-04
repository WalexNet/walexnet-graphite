# Acer Graphite

Recuperación de un Acer Aspire 5732Z como estación de desarrollo ligera con MX Linux 25.3 Xfce. Tema grafito, turquesa y naranja compartido por escritorio, terminal y editores.

## Instalación

Desde el directorio raíz, como usuario normal:

```bash
./scripts/acer-dev-setup.sh
./scripts/acer-system-tuning.sh --apply
./scripts/acer-desktop-tuning.sh --apply
```

El último script requiere sesión gráfica Xfce, no SSH. Cerrar Lazarus y Geany antes. Revisar los documentos antes de ejecutar. No es necesario volver a ejecutar en el Acer que ya está configurado. Copias de seguridad en `~/.local/share/acer-backups` y `/var/backups`.

Esta versión consolida los ajustes conocidos; los scripts reunidos no han sido probados juntos en una instalación limpia. Los paquetes y descargas externas no están fijados a una versión concreta. Los temas no incluyen archivos de fuentes.
