# Transacciones de configuración

[English](../CONFIG_TRANSACTION.md) | **Español**

## Modos de ejecución

```bash
./install.sh --modules editors --dry-run
./install.sh --modules editors --sandbox
./install.sh --modules editors --apply
```

El modo de simulación muestra el plan y valida el HOME real sin crear estado. El sandbox comprueba la disponibilidad de paquetes y despliega las configuraciones de aplicaciones instaladas en un HOME temporal. Si termina correctamente, elimina su estado; si falla, lo conserva y muestra su ruta para facilitar el diagnóstico.

Apply requiere un usuario sin privilegios y confirmación interactiva. La ausencia de paquetes obligatorios detiene la aplicación; las aplicaciones opcionales ausentes se omiten. Apply no instala paquetes ni cambia ajustes del sistema. La instalación de paquetes es un modo explícito separado; `--with-optional` no se admite con `--apply` ni `--sandbox`. No combines modos de ejecución.

## Instantáneas, bloqueo y reversión

El plan ampliado añade los dos archivos verificados de terceros. Todos los destinos se capturan antes de escribir. Ante un error ordinario o una señal gestionada se restaura la instantánea. El estado se registra en `transaction.status`.

Las nuevas instantáneas registran HOME. Las raíces de copias existentes deben pertenecer al usuario, tener permisos `0700` y no tener enlaces simbólicos en rutas ascendentes. Un bloqueo consultivo no bloqueante mediante `flock` sobre la raíz de copias coordina despliegues y restauraciones explícitas de Graphite que utilizan el mismo directorio de estado. Los estados de transacción sin resolver bloquean nuevos despliegues.

Las configuraciones sin cambios no generan instantáneas ni reparan cachés de Bat ausentes. La reversión solo elimina directorios registrados, previamente inexistentes y vacíos.

## Publicación de la caché de Bat

Cuando cambian los archivos de Bat, la transacción construye la caché en un directorio de preparación y comprueba la presencia de `walexnet-graphite` en `--list-themes`. Los archivos regulares generados en el nivel superior se publican individualmente bajo `${XDG_CACHE_HOME:-$HOME/.cache}/bat`, después de registrar sus contenidos anteriores o su ausencia en `bat-journal`. Se conservan los archivos de caché ajenos a la operación.

El diario vincula la recuperación a la misma ruta de caché; se rechazan valores personalizados de `BAT_CACHE_PATH` y rutas de caché con enlaces simbólicos. Los archivos publicados se comparan byte a byte con los preparados y se verifica el tema usando la ruta publicada antes de marcar la finalización. Si falla una comprobación, se ejecuta la reversión.

La publicación no es atómica para todo el conjunto de caché ni se coordina con otros procesos de Bat. Pueden quedar directorios de caché vacíos tras la reversión. El directorio de preparación y los archivos anteriores sustituidos se conservan en la instantánea.

## Recuperación y restauración

```bash
./scripts/recover-transaction.sh --snapshot ID --dry-run
./scripts/recover-transaction.sh --snapshot ID --apply
```

Revisa el plan antes de aplicar la recuperación. Esta se limita a instantáneas vinculadas al HOME actual. Las transacciones en preparación se marcan como abortadas sin restaurar capturas parciales; en los estados de despliegue y reversión fallida se pueden restaurar los archivos capturados. La recuperación explícita puede sobrescribir cambios existentes del usuario.

```bash
./scripts/restore.sh --list
./scripts/restore.sh --snapshot ID --dry-run
```

La aplicación de la restauración genérica está bloqueada cuando existe algún diario de registro confirmado, aunque su índice activo esté vacío. Las copias históricas sin metadatos HOME pueden seguir siendo aptas para la restauración ordinaria, sujetas a las restricciones actuales. Cuando se permite una restauración completa, también se restauran los archivos de caché registrados; se rechazan restauraciones parciales de instantáneas con diario de caché. Las instantáneas sin diario de caché siguen admitiéndose con las mismas restricciones.

Utiliza las interfaces de desinstalación y reversión que tienen en cuenta el registro para instalaciones y desinstalaciones completadas. Consulta [Desinstalación](UNINSTALLATION.md).

## Pruebas y limitaciones

```bash
bash tests/test-transaction.sh
./scripts/test-deployment.sh --modules core,terminal,editors,desktop
```

La prueba de despliegue utiliza un HOME aislado y no instala paquetes ni activa configuraciones de escritorio. Las pruebas de transacciones incluyen simulaciones de Bat; esto no demuestra compatibilidad con todas sus versiones reales.

No ejecutes editores ni reconstrucciones de caché de Bat simultáneamente con el despliegue o la restauración. Los bloqueos son consultivos y solo coordinan clientes que comparten el directorio de estado. No impiden cambios de archivos por programas ajenos. `SIGKILL` no se captura; los cambios atómicos de nombre del estado no garantizan persistencia tras un corte de alimentación. Pueden quedar directorios vacíos tras la reversión. Conserva las instantáneas y utiliza la recuperación para transacciones inconclusas.
