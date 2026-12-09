# WalexNET Graphite — Instalación explícita de paquetes

[English](../PACKAGE_INSTALLATION.md) | **Español** · [README](../../README.es.md)

Graphite separa la gestión de paquetes del despliegue de configuraciones de usuario. Ejecuta todos los comandos como usuario normal desde la raíz del repositorio.

## Planificación, instalación y despliegue

Consulta los paquetes obligatorios que faltan o incluye los paquetes opcionales en el plan:

```sh
./install.sh --modules core,terminal,editors --package-plan
./install.sh --modules core,terminal,editors --package-plan --with-optional
```

Elige una variante de instalación después de revisar el plan correspondiente:

```sh
./install.sh --modules core,terminal,editors --install-packages
./install.sh --modules core,terminal,editors --install-packages --with-optional
```

Una vez instaladas las dependencias, previsualiza y aplica el despliegue de configuraciones por separado:

```sh
./install.sh --modules core,terminal,editors --dry-run
./install.sh --modules core,terminal,editors --apply
```

## Selección de paquetes y privilegios

La selección predeterminada incluye únicamente los paquetes obligatorios que faltan. Con `--with-optional` se incluyen los paquetes opcionales disponibles; los opcionales no disponibles se omiten. Si falta algún paquete obligatorio en los repositorios, la operación se detiene. Los paquetes ya instalados no se solicitan explícitamente de nuevo. No se invoca sudo si no falta ningún paquete.

Ambos modos utilizan las bases de datos locales del gestor de paquetes para determinar la selección; no se realiza ninguna actualización implícita de estas bases durante la previsualización. La instalación de paquetes requiere consentimiento interactivo e invoca sudo únicamente para el gestor de paquetes. No ejecutes Graphite como root.

## Comportamiento del gestor de paquetes

APT utiliza `apt-get --simulate install --no-install-recommends --no-remove` para la previsualización y el comando de instalación real correspondiente.

Pacman realiza la previsualización utilizando las bases de datos locales de sincronización existentes y utiliza `pacman -Syu --needed` para la instalación real, evitando actualizaciones parciales. Esto puede actualizar todo el sistema; la previsualización no es una simulación exacta de la actualización completa.

El gestor de paquetes conserva sus propias solicitudes de confirmación. Graphite no elimina paquetes automáticamente, añade repositorios, invoca asistentes de AUR ni modifica directamente los ajustes de los servicios del sistema. Sin embargo, los scripts de mantenimiento de los paquetes pueden modificar servicios y archivos del sistema.

## Límites de las transacciones de configuración

Los cambios de paquetes no están cubiertos por las copias de configuración ni por el mecanismo de reversión. Los modos exclusivos de gestión de paquetes nunca despliegan configuraciones de usuario; realiza un nuevo dry-run después de la instalación y aplica las configuraciones por separado.

La selección de paquetes opcionales no se admite deliberadamente con `--apply` ni `--sandbox`. El gestor de paquetes administra sus propios bloqueos; los bloqueos de configuración de Graphite no abarcan las operaciones externas de gestión de paquetes.

## Documentación adicional

- [Instalación](INSTALLATION.md)
- [Compatibilidad](COMPATIBILITY.md)
- [Transacciones de configuración](../CONFIG_TRANSACTION.md) (EN)
- [Alcance del proyecto](../SCOPE.md) (EN)
