# Acciones de instalación

[English](../INSTALL_ACTIONS.md) | **Español**

## Planificación y componentes de terceros incluidos

El planificador de acciones es de solo lectura. Valida los archivos de terceros fijados a una versión concreta mediante `SHA256SUMS` e informa únicamente de las acciones correspondientes a componentes candidatos. Las sumas detectan cambios accidentales, no modificaciones maliciosas simultáneas de los archivos y de la lista de sumas.

El plan de despliegue transaccional ampliado incluye el complemento de prompt transitorio verificado y su licencia original. Ambos se gestionan mediante los mecanismos de copia de seguridad y despliegue de archivos.

## Logotipo adaptativo de Fastfetch

`graphite_fetch` selecciona PNG en Kitty local, texto en otros terminales interactivos (incluido SSH) y ningún logotipo cuando se redirige la salida. Se puede sustituir el directorio de recursos con `GRAPHITE_FASTFETCH_DIR`. `SHOW_FASTFETCH=true` utiliza esta función al iniciar la shell en sesiones interactivas locales. No se redefine el comando `fastfetch` original.

## Caché de Bat

La acción de caché admite `bat` y `batcat`. La reconstrucción y publicación de la caché están integradas en las transacciones de configuración cuando cambian los archivos de Bat. El diario de transacción gestiona la reversión de la caché. Las rutas XDG personalizadas de configuración y datos siguen sin admitirse para el despliegue. No se modifican archivos de DMS, Hyprland ni Plasma.

Consulta [Transacciones de configuración](CONFIG_TRANSACTION.md) y [Desinstalación](UNINSTALLATION.md) para conocer la gestión de caché y sus limitaciones.
