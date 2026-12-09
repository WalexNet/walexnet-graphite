# WalexNET Graphite — Exportación de configuraciones

[English](../CONFIG_EXPORT.md) | **Español**

## Propósito

El exportador reúne las configuraciones de aplicaciones instaladas localmente en un archivo comprimido para desarrollo, inspección y sincronización de configuraciones.

No despliega configuraciones, modifica los archivos fuente del repositorio ni interactúa con el registro de instalación.

## Uso

Mostrar las opciones disponibles:

```bash
./scripts/export-configs.sh --help
```

Previsualizar la exportación:

```bash
./scripts/export-configs.sh --dry-run
```

Crear un archivo de configuraciones:

```bash
./scripts/export-configs.sh
```

El archivo se crea en el directorio personal del usuario siguiendo esta convención de nombres:

```text
graphite-configs-YYYYMMDD-HHMMSS-XXXXXX.tar.gz
```

Cada exportación crea un archivo único sin sobrescribir exportaciones anteriores.

## Selección basada en el manifiesto

El exportador utiliza `configs/manifest.tsv` como fuente de correspondencias de configuración.

Solo se seleccionan las entradas marcadas como `ready`.

El exportador conserva la estructura de directorios de configuración del repositorio dentro del archivo comprimido.

Las entradas marcadas como `manual` o `experimental` quedan excluidas. Se informa de los archivos locales ausentes sin interrumpir la exportación.

## Mecanismos de seguridad

El exportador incorpora las siguientes protecciones:

- Permisos de archivo y umask restrictivos.
- Permisos del archivo comprimido establecidos en `600`.
- Validación de rutas relativas.
- Rechazo de rutas que ascienden a directorios superiores.
- Rechazo de enlaces simbólicos en rutas de configuración bajo HOME.
- Rechazo de archivos de configuración sin permiso de lectura.
- Limpieza del espacio de trabajo temporal.
- Conservación de los archivos de configuración originales.
- Ninguna modificación de los archivos fuente de configuración del repositorio.
- Sin instalación de paquetes ni elevación de privilegios.

Las entradas inseguras abortan la exportación antes de crear el archivo comprimido.

## Privacidad

Los archivos ajenos al manifiesto de configuración no se exportan automáticamente.

Esto excluye configuraciones personales no gestionadas, historiales de editores, copias de seguridad y archivos de configuración de DMS.

Sin embargo, los propios archivos gestionados pueden contener información personal o ajustes específicos del equipo. Los archivos comprimidos deben inspeccionarse antes de compartirlos o incorporar su contenido al repositorio.

## Limitaciones

Actualmente el exportador resuelve los destinos del manifiesto con respecto a HOME.

Las ubicaciones alternativas de directorios XDG no se resuelven automáticamente.

El exportador no incluye componentes de terceros integrados, datos del registro de instalación ni instantáneas de transacciones de configuración.

Una exportación no es una copia de seguridad completa del sistema y no debe utilizarse en sustitución de los mecanismos de restauración de Graphite.

Las comprobaciones de rutas no están diseñadas para proteger frente a modificaciones maliciosas simultáneas del sistema de archivos.

## Pruebas

Ejecutar la suite específica de exportación:

```bash
bash tests/test-export.sh
```

La suite utiliza un HOME temporal aislado y un repositorio simulado.

Comprueba la creación del archivo comprimido, el comportamiento de dry-run, la selección de archivos, los permisos, la integridad binaria, la exclusión de archivos no gestionados, el rechazo de rutas inseguras y enlaces simbólicos y la conservación de las configuraciones originales.

## Documentación relacionada

- [Manifiesto de configuración](../CONFIG_MANIFEST.md)
- [Configuración local](LOCAL_CONFIGURATION.md)
- [Transacciones de configuración](../CONFIG_TRANSACTION.md)
- [Registro de instalación](../INSTALLATION_REGISTRY.md)
- [Desarrollo](../DEVELOPMENT.md)
