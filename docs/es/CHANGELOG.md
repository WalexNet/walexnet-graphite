# Historial de cambios

[English](../CHANGELOG.md) | **Español**

## 2.1.0 — 2026-12-11

- Tema WalexNET Graphite para Kate, gestionado por el módulo desktop sin instalar el editor ni activar el tema automáticamente.
- Integración con manifiesto, copias, transacciones, registro, adopción histórica, exportación y desinstalación. Solo se autoriza el archivo del tema; las preferencias y otros temas permanecen intactos.
- Nueva prueba `tests/test-kate.sh`. Validación del commit `ab2b712` (11 de diciembre de 2026): 30/30 scripts en cada entorno, Manjaro (34 s), MX Linux (108 s) y Debian Server 13.8 (100 s); sin fallos ni omisiones. Las pruebas no certifican la representación gráfica de Kate.

## 2.0.1 — 2026-12-11

- Menú interactivo en español e inglés, instalación completa por perfil y simulación de paquetes.
- Inclusión de dependencias opcionales disponibles; exclusión de Free Pascal y Lazarus en modo completo.
- Enlaces bat/fd gestionados, instalación local de Nerd Font con suma de verificación fija y configuración reversible de la shell de inicio.
- Selección persistente del perfil de Starship, aviso final mejorado y glifo de reloj U+F017.
- Validación comunicada: 29/29 scripts de regresión en Manjaro e instalación limpia de escritorio en Debian 13; Zsh y fzf funcionan tras iniciar una sesión nueva. Pendientes la desinstalación final y la publicación.

## 2.0.0 — 2026-12-09

### Añadido

- Arquitectura de instalación modular, adaptadores APT y Pacman, detección de distribuciones y perfiles de instalación.
- Temas Graphite compartidos, variantes configurables de Starship e identidad visual adaptable de Fastfetch.
- Manifiesto declarativo de configuración, planificación de acciones de solo lectura y validación previa al despliegue.
- Instalación explícita de paquetes obligatorios y opcionales, separada del despliegue de configuraciones.
- Despliegue en sandbox aislado, aplicación transaccional de configuraciones, copias, reversión y recuperación de transacciones interrumpidas.
- Registro persistente de instalación, adopción histórica, desinstalación transaccional y reversión de la última desinstalación completada.
- Publicación y conciliación de caché de Bat mediante diarios de transacción.
- Exportación basada en el manifiesto, simulación, validación de rutas y rechazo de enlaces simbólicos.
- Detección de ejecutables Starship y Fastfetch instalados externamente, con rutas y contadores en los informes de dependencias.
- Pruebas automatizadas de regresión, integración del ciclo de vida, exportación y compatibilidad de paquetes externos.
- Documentación bilingüe en inglés y español, normas de desarrollo y contribución.

### Cambiado

- Separación de la optimización del sistema operativo del alcance de configuración de aplicaciones de Graphite.
- Sustitución del descubrimiento recursivo de configuraciones por una selección explícita de exportación basada en el manifiesto.
- Actualización del logotipo hexagonal Graphite con NET en naranja y eliminación de recursos obsoletos de Acer del árbol actual.

### Corregido

- Adaptaciones de compatibilidad con Debian y MX Linux.
- Solicitudes redundantes de instalación de paquetes para ejecutables independientes compatibles ya disponibles en PATH.
- Integración portable de fzf.

### Validación

- Suite de regresión: 19/19 scripts superados en Manjaro y MX Linux durante el desarrollo. Pendientes la validación completa de publicación y la revisión de pruebas omitidas.

## 1.0.0 — 2026-12-04

Primera consolidación: configuraciones separadas, temas Lazarus/Geany, soporte Kitty, Nerd Fonts, Starship Powerline y prompt transitorio, Fastfetch con alineación manual, Conky persistente, Xfconf y optimización ZRAM/journal. En esa etapa quedaron pendientes la prueba integral en instalación limpia y la fijación de versiones de dependencias externas. La optimización del sistema es funcionalidad histórica, fuera del alcance de la versión 2.0.
