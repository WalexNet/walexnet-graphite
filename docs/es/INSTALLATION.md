# WalexNET Graphite — Instalación

[English](../INSTALLATION.md) | **Español** · [README](../../README.es.md)

## Requisitos

- Una distribución Linux basada en Debian o Arch Linux.
- Bash.
- Una cuenta de usuario normal, sin privilegios de root.
- Acceso al gestor de paquetes de la distribución cuando se instalen dependencias.
- Una terminal interactiva para desplegar configuraciones e instalar paquetes.

Se recomienda una Nerd Font compatible para representar correctamente los símbolos de terminal y los elementos decorativos del prompt.

Ejecuta los siguientes comandos desde la raíz del repositorio de Graphite. No ejecutes el instalador como root ni antepongas `sudo`.

## Detección del sistema

```bash
./install.sh --detect
```

Graphite detecta la distribución, el gestor de paquetes, los recursos de hardware y el entorno gráfico. La detección es de solo lectura y no modifica el sistema operativo.

## Perfiles de instalación

```bash
./install.sh --list-profiles
```

Perfiles disponibles:

- `lightweight`: entorno de desarrollo ligero.
- `workstation`: estación de trabajo para desarrollo general.
- `server`: entorno de servidor sin escritorio gráfico.

## Módulos disponibles

```bash
./install.sh --list-modules
```

Los módulos pueden seleccionarse de forma independiente o combinarse con un perfil. En los siguientes pasos se utiliza `workstation` como ejemplo.

## Paso 1 — Consultar los paquetes necesarios

```bash
./install.sh --profile workstation --package-plan
```

Para incluir las dependencias opcionales:

```bash
./install.sh --profile workstation --package-plan --with-optional
```

Revisa la disponibilidad de los paquetes antes de continuar. Consulta [Instalación de paquetes](PACKAGE_INSTALLATION.md).

## Paso 2 — Instalar dependencias

```bash
./install.sh --profile workstation --install-packages
```

Las dependencias opcionales requieren una selección explícita:

```bash
./install.sh --profile workstation --install-packages --with-optional
```

Elige la variante adecuada; no es necesario ejecutar ambas. Graphite solicita confirmación antes de instalar paquetes.

En distribuciones basadas en Arch Linux, Pacman puede realizar una actualización completa del sistema. Los cambios del gestor de paquetes no están cubiertos por las copias de configuración ni por el mecanismo de reversión de Graphite. Los scripts de mantenimiento de los paquetes también pueden modificar archivos o servicios del sistema.

## Paso 3 — Previsualizar el despliegue de configuraciones

```bash
./install.sh --profile workstation --dry-run
```

El instalador evalúa los módulos seleccionados, las aplicaciones disponibles, el manifiesto de configuración y las comprobaciones previas al despliegue. No se modifican archivos de configuración ni paquetes. La planificación es el modo de ejecución predeterminado.

## Paso 4 — Probar el despliegue aislado

```bash
./install.sh --profile workstation --sandbox
```

El sandbox despliega las configuraciones seleccionadas en un entorno temporal sin modificar el HOME real del usuario. Es una prueba de despliegue de configuraciones, no una instalación de paquetes ni un aislamiento completo del sistema operativo.

## Paso 5 — Aplicar las configuraciones

```bash
./install.sh --profile workstation --apply
```

El despliegue de configuraciones requiere confirmación interactiva. Los archivos gestionados existentes se protegen mediante los mecanismos de transacciones y copias de seguridad. Los registros de instalación se almacenan en el registro persistente de Graphite.

El modo apply nunca instala paquetes. Revisa el plan antes de confirmar y repite el dry-run si han cambiado las dependencias o las configuraciones locales.

## Aplicaciones gráficas

El módulo desktop puede añadirse explícitamente:

```bash
./install.sh --profile workstation --modules desktop --dry-run
```

Revisa el plan antes de aplicarlo:

```bash
./install.sh --profile workstation --modules desktop --apply
```

Graphite no modifica entornos de escritorio ni compositores. Instala por separado las dependencias que falten, si es necesario.

## Instalación en servidores

```bash
./install.sh --profile server --package-plan
./install.sh --profile server --install-packages
./install.sh --profile server --dry-run
./install.sh --profile server --apply
```

Revisa cada etapa antes de continuar. Las instalaciones sin escritorio gráfico no requieren un emulador de terminal gráfico.

## Personalización local

Los ajustes personales deben mantenerse separados de las configuraciones gestionadas por Graphite.

Consulta [Configuración local](../LOCAL_CONFIGURATION.md) (en inglés por el momento).

## Desinstalación

Consulta el registro de instalación:

```bash
./uninstall.sh --status
```

Previsualiza la desinstalación:

```bash
./uninstall.sh --dry-run
```

Aplica la desinstalación:

```bash
./uninstall.sh --apply
```

La desinstalación requiere confirmación interactiva. También pueden seleccionarse módulos individuales:

```bash
./uninstall.sh --modules editors --dry-run
./uninstall.sh --modules editors --apply
```

El ejemplo por módulos es una alternativa a la desinstalación completa. Consulta [Desinstalación](../UNINSTALLATION.md) para conocer el comportamiento del registro, la gestión de conflictos y los procedimientos de restauración (en inglés por el momento).

## Documentación adicional

- [Compatibilidad](COMPATIBILITY.md)
- [Alcance del proyecto](../SCOPE.md) (EN)
- [Instalación de paquetes](PACKAGE_INSTALLATION.md)
- [Transacciones de configuración](../CONFIG_TRANSACTION.md) (EN)
- [Registro de instalación](../INSTALLATION_REGISTRY.md) (EN)
- [Adopción de instalaciones históricas](../HISTORICAL_ADOPTION.md) (EN)
