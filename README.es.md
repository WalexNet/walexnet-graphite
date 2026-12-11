<div align="center">
  <img src="assets/walexnet-graphite.svg" alt="WalexNET Graphite GNU/Linux" width="180">
  <h1>WalexNET Graphite</h1>
  <p>Un conjunto modular de herramientas de configuración para Linux, orientado a la productividad en terminal y los entornos de desarrollo.</p>
  <p><a href="README.md">English</a> | <strong>Español</strong></p>
  <p><code>2.0.1</code> · <a href="LICENSE">GPL-3.0-or-later</a> · Debian / APT · Arch / Pacman</p>
</div>

WalexNET Graphite reúne configuraciones del shell, herramientas de terminal, temas de editores y esquemas de color de aplicaciones en un sistema de instalación portable, modular y recuperable. Desarrollado inicialmente para una estación de trabajo Linux ligera, ha evolucionado hasta convertirse en un conjunto independiente de herramientas de configuración para distribuciones basadas en Debian y Arch.

## Características

- Arquitectura modular de instalación, detección del entorno y perfiles configurables.
- Paleta de colores Graphite compartida, alias, funciones y atajos de teclado del shell.
- Herramientas de productividad en terminal, configuración de editores y resaltado de sintaxis.
- Gestión de dependencias obligatorias y opcionales.
- Planificación sin aplicar cambios (dry-run) y despliegue en un entorno aislado (sandbox).
- Instalación y desinstalación transaccional de configuraciones.
- Registro persistente de instalación, copias de seguridad y restauración de configuraciones.
- Adopción de instalaciones existentes de Graphite.
- Exportación de configuraciones basada en el manifiesto.
- Pruebas automatizadas de compatibilidad e integración.

## Aplicaciones

| Aplicación | Integración |
|---|---|
| Zsh | Configuración del shell, alias, funciones y atajos de teclado |
| Starship | Prompt personalizado y variantes según el perfil |
| eza | Integración para el listado de directorios |
| bat | Tema Graphite de resaltado de sintaxis |
| fd | Integración para la búsqueda de archivos |
| fzf | Búsqueda interactiva y vistas previas |
| zoxide | Navegación entre directorios |
| Fastfetch | Configuración personalizada y logotipo Graphite |
| Kitty | Configuración del terminal y esquema de color |
| XFCE Terminal | Esquema de color Graphite |
| Micro | Configuración del editor, atajos de teclado y tema |
| Vim | Configuración del editor y esquema de color |
| Geany | Esquema de color del editor |
| Kate | Tema de color y resaltado de sintaxis |
| Lazarus | Esquema de color del editor de código fuente |
| Conky | Configuraciones manuales y experimentales |

## Compatibilidad con distribuciones

Graphite dispone de adaptadores de gestión de paquetes para distribuciones basadas en Debian que utilizan APT y distribuciones basadas en Arch que utilizan Pacman. Los principales entornos de desarrollo y validación son Manjaro, Debian y MX Linux.

Consulta [Compatibilidad](docs/es/COMPATIBILITY.md) para conocer la información específica de cada distribución y su estado de validación. La compatibilidad con un gestor de paquetes no implica que se hayan probado todas las distribuciones derivadas.

## Perfiles de instalación

| Perfil | Finalidad |
|---|---|
| `lightweight` | Entornos de desarrollo en equipos con recursos limitados |
| `workstation` | Estaciones de trabajo de desarrollo y administración general |
| `server` | Sistemas sin entorno gráfico y sesiones de terminal remotas |

Graphite recomienda un perfil en función de la sesión gráfica detectada y la memoria RAM disponible. También es posible seleccionar un perfil explícitamente.

## Módulos

| Módulo | Descripción |
|---|---|
| `core` | Herramientas básicas de línea de comandos |
| `terminal` | Configuración del shell y productividad en terminal |
| `editors` | Configuraciones de Micro y Vim |
| `development` | Herramientas de desarrollo y compiladores |
| `networking` | Herramientas de administración de redes |
| `desktop` | Aplicaciones gráficas y temas opcionales |

Los módulos pueden seleccionarse de forma independiente o combinarse con un perfil de instalación.

## Primeros pasos

Ejecuta todos los comandos de Graphite desde la raíz del repositorio como usuario normal. No ejecutes el instalador como root. Se pueden solicitar privilegios elevados para la instalación explícita de paquetes mediante el gestor de paquetes de la distribución.

### Instalación rápida

Ejecuta el menú interactivo y elige escritorio, instalación ligera o servidor. Las opciones 4–6 simulan las dependencias, la 7 muestra el estado y la 8 inicia la desinstalación. Confirma cada cambio solicitado.

```bash
./install.sh
```

Para utilizar directamente la línea de comandos, simula primero e instala después:

```bash
./install.sh --profile workstation --full-plan
./install.sh --profile workstation --full
```

El modo completo incluye dependencias opcionales disponibles, excluye Free Pascal y Lazarus, despliega configuraciones, crea los enlaces bat/fd que falten, instala o reutiliza una Nerd Font en perfiles gráficos y ofrece establecer Zsh como shell de inicio. Cierra completamente la sesión gráfica o SSH y vuelve a entrar. Si faltan símbolos, selecciona la fuente indicada en las preferencias del terminal. El menú sigue el idioma del sistema; `GRAPHITE_LANG=es` o `GRAPHITE_LANG=en` permite cambiarlo. Algunos diagnósticos siguen en inglés. Consulta [instalación](docs/es/INSTALLATION.md) para conocer los requisitos y límites de recuperación.

### Detección del sistema

```bash
./install.sh --detect
```

### Perfiles y módulos disponibles

```bash
./install.sh --list-profiles
./install.sh --list-modules
```

### Previsualizar una instalación

```bash
./install.sh --profile workstation --dry-run
```

### Seleccionar módulos individuales

```bash
./install.sh --modules terminal,editors --dry-run
```

### Previsualizar la instalación de dependencias

```bash
./install.sh --profile workstation --package-plan
```

### Instalar las dependencias obligatorias

```bash
./install.sh --profile workstation --install-packages
```

Las dependencias opcionales pueden incluirse explícitamente:

```bash
./install.sh --profile workstation --install-packages --with-optional
```

> En distribuciones basadas en Arch, la instalación de paquetes puede implicar una actualización completa del sistema mediante Pacman. Los cambios del gestor de paquetes no están cubiertos por la reversión de configuraciones de Graphite.

### Probar el despliegue de configuraciones

```bash
./install.sh --profile workstation --sandbox
```

El sandbox despliega las configuraciones en un directorio HOME temporal sin modificar la configuración real del usuario.

### Aplicar las configuraciones

```bash
./install.sh --profile workstation --apply
```

El despliegue de configuraciones requiere confirmación interactiva explícita. El modo apply no instala paquetes.

### Incluir aplicaciones gráficas

```bash
./install.sh --profile workstation --modules desktop --dry-run
```

Consulta [Instalación](docs/es/INSTALLATION.md) para conocer el procedimiento completo y [Desinstalación](docs/es/UNINSTALLATION.md) para las instrucciones de eliminación y restauración.

## Seguridad de las configuraciones

La planificación es el modo de ejecución predeterminado. Graphite separa la instalación de paquetes del despliegue de configuraciones. Los cambios de configuración se validan antes del despliegue y se gestionan mediante los mecanismos de transacciones y registro de instalación.

El proyecto incluye funciones de:

- Copias de seguridad de configuraciones.
- Recuperación de transacciones.
- Seguimiento de instalaciones.
- Planificación de la desinstalación.
- Restauración de configuraciones.
- Adopción de instalaciones históricas.

La instalación de paquetes y las actualizaciones del gestor de paquetes quedan fuera del mecanismo de reversión de transacciones de configuración.

## Alcance del proyecto

WalexNET Graphite se centra en la configuración de aplicaciones, la productividad en terminal y los entornos de desarrollo. No realiza optimizaciones del sistema operativo ni tareas de mantenimiento general del sistema.

Graphite no modifica servicios del sistema, parámetros del kernel, configuración de swap, opciones de arranque, reglas de firewall ni configuraciones del entorno de escritorio. DMS, Hyprland, KDE Plasma y XFCE quedan fuera del alcance de configuración del proyecto; el tema opcional de XFCE Terminal es una integración a nivel de aplicación.

Consulta [Alcance del proyecto](docs/es/SCOPE.md).

## Estructura del proyecto

```text
walexnet-graphite/
├── assets/
├── configs/
├── distros/
├── docs/
├── lib/
├── modules/
├── profiles/
├── scripts/
├── tests/
├── vendor/
├── install.sh
├── uninstall.sh
├── LICENSE
├── README.md
├── README.es.md
└── VERSION
```

## Documentación

Consulta el [índice completo de documentación](docs/es/INDEX.md).

### Guías de usuario

- [Instalación](docs/es/INSTALLATION.md)
- [Compatibilidad](docs/es/COMPATIBILITY.md)
- [Instalación de paquetes](docs/es/PACKAGE_INSTALLATION.md)
- [Configuración local](docs/es/LOCAL_CONFIGURATION.md)
- [Desinstalación](docs/es/UNINSTALLATION.md)
- [Exportación de configuraciones](docs/es/CONFIG_EXPORT.md)
- [Adopción de instalaciones históricas](docs/es/HISTORICAL_ADOPTION.md)

### Arquitectura y desarrollo

- [Alcance del proyecto](docs/es/SCOPE.md)
- [Manifiesto de configuraciones](docs/es/CONFIG_MANIFEST.md)
- [Validación previa de configuraciones](docs/es/CONFIG_PREFLIGHT.md)
- [Acciones de instalación](docs/es/INSTALL_ACTIONS.md)
- [Transacciones de configuración](docs/es/CONFIG_TRANSACTION.md)
- [Registro de instalación](docs/es/INSTALLATION_REGISTRY.md)
- [Pruebas de integración](docs/es/INTEGRATION_TESTING.md)
- [Desarrollo](docs/es/DEVELOPMENT.md)

### Versiones y licencias

- [Historial de cambios](docs/es/CHANGELOG.md)
- [Componentes de terceros](docs/es/THIRD_PARTY.md)

## Estado de desarrollo

WalexNET Graphite 2.0.1 es la versión estable. La integración de Kate se prepara para la versión 2.1.0, aún sin publicar. VERSION permanece en 2.0.1. El 11 de diciembre de 2026 se superaron 30/30 scripts de regresión en Manjaro, sin fallos ni omisiones. La validación de esta integración en MX Linux y Debian Server queda pendiente.

## Licencia

WalexNET Graphite se distribuye bajo la Licencia Pública General de GNU, versión 3.0 o posterior. Los componentes de terceros conservan sus respectivas licencias.

Consulta [LICENSE](LICENSE) y [Componentes de terceros](docs/es/THIRD_PARTY.md).

## Autor

WalexNET

Copyright © 2026 WalexNET.
