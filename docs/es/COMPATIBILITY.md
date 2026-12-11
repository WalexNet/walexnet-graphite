# WalexNET Graphite — Compatibilidad

[English](../COMPATIBILITY.md) | **Español** · [README](../../README.es.md)

## Familias de distribuciones compatibles

WalexNET Graphite proporciona adaptadores de gestión de paquetes para distribuciones Linux basadas en Debian y Arch Linux.

| Distribución | Gestor de paquetes | Estado de validación |
|---|---|---|
| Manjaro | Pacman | 30/30 scripts de regresión superados el 11 de diciembre de 2026 |
| Debian | APT | Debian Server 13.8: 30/30 scripts superados; instalación limpia de escritorio Debian 13 comunicada anteriormente |
| MX Linux | APT | 30/30 scripts de regresión superados el 11 de diciembre de 2026 |
| Arch Linux | Pacman | Adaptador compatible; validación pendiente |
| Ubuntu | APT | Adaptador compatible; validación pendiente |
| Linux Mint | APT | Adaptador compatible; validación pendiente |
| EndeavourOS | Pacman | Adaptador compatible; validación pendiente |
| CachyOS | Pacman | Adaptador compatible; validación pendiente |

Validación del commit de integración `ab2b712` el 11 de diciembre de 2026, con VERSION 2.0.1 y modo estricto. Los resultados no certifican todas las versiones, configuraciones de hardware ni el ciclo completo de instalación.

| Entorno | Kernel | Scripts superados | Fallos | Omisiones | Duración |
|---|---|---:|---:|---:|---:|
| Manjaro (rolling) | `6.12.117-1-MANJARO` | 30/30 | 0 | 0 | 34 s |
| MX Linux (versión no confirmada) | No confirmado | 30/30 | 0 | 0 | 108 s |
| Debian Server 13.8 (Trixie) | `6.12.115+deb13.1-amd64` | 30/30 | 0 | 0 | 100 s |

Las pruebas no certifican la representación gráfica de Kate ni sustituyen las pruebas de instalación real.

La detección de una distribución no garantiza que todos los paquetes obligatorios u opcionales estén disponibles en los repositorios configurados.

## Perfiles de instalación

Graphite proporciona tres perfiles de instalación:

- **Lightweight:** entornos gráficos en equipos con recursos limitados.
- **Workstation:** entornos gráficos destinados al desarrollo general y la administración.
- **Server:** entornos sin escritorio gráfico y sesiones de terminal remotas.

La recomendación automática del perfil tiene en cuenta la sesión gráfica actual y la memoria RAM disponible. El usuario puede seleccionar explícitamente otro perfil.

## Entornos de referencia

El proyecto utiliza los siguientes entornos para el desarrollo y las pruebas de compatibilidad:

- Manjaro Linux con Hyprland y KDE Plasma.
- Debian Server sin escritorio gráfico.
- MX Linux con XFCE en hardware antiguo.

Estos entornos son referencias para las pruebas, no requisitos de instalación.

## Compatibilidad de terminales

Kitty requiere hardware gráfico y controladores compatibles. XFCE Terminal ofrece una alternativa para sistemas en los que Kitty no está disponible o no resulta adecuado.

Las instalaciones sin escritorio gráfico no requieren un emulador de terminal gráfico.

Graphite adapta la configuración de terminal a las aplicaciones disponibles en el sistema de destino.

## Compatibilidad de Kate

El tema requiere el módulo desktop, el ejecutable `kate` disponible, una sesión X11 o Wayland detectada y las rutas convencionales de HOME. Graphite no instala Kate automáticamente. La prueba simula la detección y no certifica la representación gráfica en todas las versiones de Kate o KDE Frameworks.

## Fuentes

Algunos símbolos de terminal y elementos decorativos del prompt requieren una Nerd Font compatible.

Los archivos de fuentes no se distribuyen como parte de WalexNET Graphite.

## Independencia del escritorio

WalexNET Graphite no configura ni optimiza entornos de escritorio, gestores de pantalla, gestores de ventanas ni compositores.

Las configuraciones de DMS, Hyprland, KDE Plasma y XFCE quedan fuera del alcance del proyecto.

Los temas y archivos de configuración de aplicaciones específicas pueden desplegarse independientemente del entorno de escritorio.

## Independencia del sistema

Graphite no modifica directamente:

- Parámetros del kernel.
- Swap o ZRAM.
- Servicios del sistema.
- Configuración de arranque.
- Ajustes del registro del sistema (journal).
- Configuración de red o firewall.
- Configuración de almacenamiento.

La instalación de paquetes puede, sin embargo, provocar cambios en el sistema mediante scripts de mantenimiento de paquetes o actualizaciones. Consulta [Instalación de paquetes](PACKAGE_INSTALLATION.md) y [Alcance del proyecto](SCOPE.md).

## Validación de compatibilidad

Una distribución solo debe considerarse validada después de superar las pruebas de planificación de dependencias, comprobaciones previas de configuración, instalación, verificación funcional, desinstalación y restauración.

Los resultados de compatibilidad deben identificar la distribución y la versión probadas. Consulta [Pruebas de integración](INTEGRATION_TESTING.md).

## Ejecutables instalados externamente

Graphite reconoce instalaciones de Starship y Fastfetch que no están gestionadas por el gestor de paquetes de la distribución.

Los ejecutables independientes compatibles se identifican como `external` cuando se encuentran en PATH y se excluyen de las solicitudes de instalación de dependencias.

Los paquetes instalados mediante APT o Pacman mantienen la prioridad en los informes de dependencias.

Esta detección está limitada deliberadamente a Starship y Fastfetch. No se considera que cualquier ejecutable sea equivalente a un paquete de la distribución.

Este mecanismo no valida de forma independiente las versiones, la procedencia ni la integridad de los ejecutables externos.
