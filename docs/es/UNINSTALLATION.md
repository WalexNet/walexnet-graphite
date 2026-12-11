# Desinstalación y restauración

[English](../UNINSTALLATION.md) | **Español**

## Interfaz pública actual

Consulta el registro y revisa las acciones propuestas antes de aplicar cambios:

```bash
./uninstall.sh --status
./uninstall.sh --dry-run
```

La planificación es el modo predeterminado. Ninguno de los comandos modifica archivos ni instantáneas. Un bloqueo compartido impide escrituras simultáneas de Graphite durante la planificación.

Para limitar la selección, utiliza un módulo o una lista separada por comas. Comienza con una prueba selectiva:

```bash
./uninstall.sh --modules editors --dry-run
./uninstall.sh --modules editors --apply
```

Para desinstalar toda la selección registrada:

```bash
./uninstall.sh --apply
```

La aplicación pública requiere un usuario sin privilegios de root, entrada y salida estándar interactivas, la estructura de configuración habitual relativa a HOME, ausencia del marcador de sandbox y confirmación explícita bajo el bloqueo exclusivo. Cualquier entrada protegida en los módulos seleccionados impide toda la desinstalación pública. Selecciona menos módulos o resuelve el conflicto manualmente. La planificación no garantiza el éxito. El plan se comprueba de nuevo después de la confirmación y se verifican el hash y los permisos del archivo instalado inmediatamente antes de aplicar cada cambio.

## Recursos adicionales de la instalación completa

Tras la transacción de configuración, la desinstalación ofrece por separado retirar los enlaces de compatibilidad registrados (core), restaurar la shell de inicio original (terminal) y retirar el paquete de fuentes gestionado si permanece intacto (desktop). Conserva los recursos preexistentes. Estas fases tienen comprobaciones y confirmaciones independientes. Rechazar una fase posterior o sufrir un fallo no revierte la desinstalación de configuraciones; se pueden atender los recursos restantes en ejecuciones posteriores. Los paquetes permanecen instalados. La reversión de la desinstalación restaura únicamente configuraciones, no estos recursos independientes. Cierra la sesión y vuelve a entrar tras restaurar la shell.

## Requisitos de elegibilidad y acciones

Solo pueden incluirse los destinos exactos del manifiesto actual marcados como `ready` y los dos archivos de terceros incluidos en el proyecto. Los archivos no registrados quedan excluidos. El hash del contenido actual, los permisos y el propietario deben coincidir con lo esperado en el registro. Se comprueba la procedencia de la copia de seguridad y los permisos originales; los bytes originales históricos no disponen de un hash registrado.

Las acciones de planificación incluyen:

- `restore`: restaurar el primer original conocido.
- `remove`: eliminar un archivo que no existía originalmente.
- `keep-modified`, `keep-missing`, `keep-conflict`, `keep-invalid-original`: proteger archivos modificados, ausentes, en conflicto o con originales no válidos.
- `defer-bat-cache`: aplazar los archivos de Bat cuando no pueda conciliarse su caché.

En la transacción de configuración solo se ejecutan las acciones de restauración y eliminación. Se conservan los paquetes y directorios de configuración. El diario de desinstalación captura los archivos previos a la operación para permitir la reversión y la recuperación tras interrupciones. Un registro `removed` solo se reproduce si corresponde a una transacción de desinstalación completada; debe coincidir con un registro previo activo y con el archivo capturado. Las instalaciones posteriores inician un nuevo ciclo de gestión. La adopción histórica excluye cualquier ruta registrada anteriormente, incluidas las eliminadas.

## Conciliación de la caché de Bat

El plan público incluye Bat. Las comprobaciones previas verifican el ejecutable y la ubicación de la caché antes de confirmar. Si algún archivo registrado de Bat no es elegible, se aplazan en grupo todos los demás archivos elegibles de Bat.

La caché se reconstruye desde el directorio de configuración restante con `BAT_CONFIG_PATH=/dev/null`, evitando cargar una selección de tema posiblemente obsoleta. La compilación se prepara en la instantánea de desinstalación, se comprueba el listado de temas, se registran los archivos de caché reemplazados antes de publicarlos y se verifican los bytes publicados y el listado de temas. Un fallo de compilación o publicación revierte la configuración y la caché. Los demás archivos de caché quedan intactos. No se adopta ni restaura una caché histórica como estado de referencia. La caché preparada se conserva en la instantánea.

## Deshacer una desinstalación completada

Sustituye `ID` por el identificador de finalización de la desinstalación que muestra Graphite:

```bash
./scripts/undo-uninstall.sh --snapshot ID --dry-run
./scripts/undo-uninstall.sh --snapshot ID --apply
```

Solo puede deshacerse el último diario de desinstalación completado del registro, con las mismas protecciones interactivas. No instales ni adoptes nada entre la desinstalación y su reversión. Cierra las aplicaciones que puedan escribir su configuración durante la operación.

Todos los destinos deben seguir coincidiendo con el estado posterior a la desinstalación (bytes y permisos originales, o ausencia), y la copia de desinstalación debe coincidir con el SHA-256 y los permisos de la instalación anterior. Un conflicto rechaza toda la operación. La reversión toma una nueva instantánea de este estado, repone los bytes guardados de Graphite y confirma una nueva entrada normal del registro. El estado original es equivalente en bytes y permisos, pero cambia el ID de su instantánea. La caché de Bat se reconstruye a partir de los temas actuales, incluidas las incorporaciones posteriores, con reversión en caso de fallo.

## Recuperación y limitaciones

Conserva todas las instantáneas. El comando genérico `restore.sh --apply` está bloqueado si existe algún diario confirmado del registro, incluso cuando su índice activo está vacío: las restauraciones antiguas todavía no pueden conciliar el historial del registro. La restauración genérica también rechaza los diarios de desinstalación y reversión. La recuperación de transacciones incompletas es independiente y utiliza el script de recuperación existente.

Ni la desinstalación ni su reversión eliminan paquetes o directorios de configuración. La retirada independiente de fuentes puede eliminar el directorio del paquete de fuentes gestionado. La durabilidad ante cortes de alimentación, las escrituras simultáneas de terceros y la prueba criptográfica de los originales históricos quedan fuera de las garantías. El bloqueo cooperativo solo coordina operaciones de Graphite.

## Pruebas

`tests/test-uninstall.sh` prueba la función interna `uninstall_run` en un HOME temporal. `tests/test-uninstall-cli.sh` utiliza la configuración real de Vim en un HOME temporal y un pseudoterminal (`script` de util-linux) para comprobar la aplicación pública y su reversión, el rechazo no interactivo, la cancelación y el rechazo de archivos modificados. Se omite si Vim o script no están disponibles. La prueba aísla el entorno, pero no constituye un sandbox de seguridad del sistema operativo. Otras suites cubren fallos simulados de Bat y la integración interna de configuraciones reales. La compatibilidad con Bat real debe validarse por separado de las pruebas simuladas.

## Nota histórica de desarrollo

Las revisiones anteriores limitaban `uninstall_run` y `undo_uninstall_run` a un HOME y estado aislados en `/tmp`, rechazaban la aplicación pública y, inicialmente, aplazaban Bat. La opción interna `uninstall_run core 1` introdujo la conciliación de Bat. Estas restricciones describen etapas anteriores del desarrollo, no la interfaz pública actual documentada arriba.

## Documentación relacionada

- [Instalación](INSTALLATION.md)
- [Registro de instalación](INSTALLATION_REGISTRY.md)
- [Transacciones de configuración](CONFIG_TRANSACTION.md)
- [Adopción histórica](HISTORICAL_ADOPTION.md)
