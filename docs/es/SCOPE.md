# WalexNET Graphite — Alcance del proyecto

[English](../SCOPE.md) | **Español**

## Propósito

WalexNET Graphite es un conjunto modular de herramientas de configuración para Linux centrado en la productividad en terminal, las herramientas de desarrollo y una identidad visual coherente entre las aplicaciones compatibles.

Está destinado a distribuciones basadas en Debian y Arch, tanto estaciones de trabajo como equipos de recursos limitados y servidores sin entorno gráfico.

## Funcionalidades incluidas

- Configuración de la shell y productividad en línea de comandos.
- Configuración de terminales y esquemas de colores.
- Configuración de editores y resaltado de sintaxis.
- Identidad visual y paleta de colores compartidas.
- Instalación de dependencias obligatorias y opcionales.
- Detección de distribuciones y perfiles de instalación.
- Validación de configuraciones y planificación del despliegue.
- Instalación y desinstalación transaccional de configuraciones.
- Registro persistente de instalación.
- Copias de seguridad, restauración y recuperación de configuraciones.
- Adopción de instalaciones existentes de Graphite.
- Pruebas de compatibilidad y documentación técnica.
- Instalación completa explícita, fuentes locales gestionadas, enlaces de compatibilidad y configuración reversible de la shell de inicio.

## Funcionalidades excluidas

WalexNET Graphite no optimiza el sistema operativo ni realiza mantenimiento general del sistema.

Las siguientes operaciones quedan expresamente fuera del alcance:

- Eliminación de paquetes huérfanos o sin uso.
- Eliminación de aplicaciones o fuentes que no pertenezcan a Graphite.
- Habilitación, deshabilitación o enmascaramiento de servicios del sistema.
- Optimización del arranque.
- Modificación de parámetros del kernel.
- Configuración de swap y ZRAM.
- Configuración del diario del sistema.
- Optimización del almacenamiento y sistemas de archivos.
- Cambios en el firewall y la configuración de red.
- Modificación de entornos de escritorio y compositores.

Los procedimientos de optimización específicos de cada sistema deben mantenerse independientes de WalexNET Graphite.

## Principios de instalación

El instalador debe ejecutarse como usuario sin privilegios. Solo se pueden solicitar privilegios elevados al instalar explícitamente dependencias mediante el gestor de paquetes de la distribución.

La ejecución interactiva sin argumentos abre un menú; la planificación y el menú no autorizan cambios.

Los cambios de configuración deben solicitarse explícitamente, validarse y ser recuperables.

Las configuraciones existentes del usuario deben protegerse mediante los mecanismos de copias de seguridad y transacciones del proyecto.

Las personalizaciones locales y los datos personales no deben distribuirse con el proyecto.

WalexNET Graphite no debe modificar la configuración de DMS, Hyprland, KDE Plasma, XFCE ni otros entornos de escritorio.

## Compatibilidad

El proyecto puede detectar características del sistema operativo, recursos de hardware, aplicaciones disponibles y entornos gráficos para determinar la compatibilidad y recomendar perfiles de instalación adecuados.

La detección no autoriza modificaciones del sistema operativo.

## Política de desarrollo

Las nuevas funcionalidades deben respetar el alcance del proyecto y preservar la integridad del manifiesto de configuración, el sistema de transacciones, el registro de instalación y los mecanismos de restauración.

Los cambios deben acompañarse de pruebas y documentación adecuadas.
