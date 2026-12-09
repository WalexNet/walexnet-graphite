# Registro de instalación (formato 1)

[English](../INSTALLATION_REGISTRY.md) | **Español**

## Arquitectura

El registro es un índice de solo lectura reconstruido a partir de instantáneas de despliegue confirmadas. No es una segunda base de datos mutable. Cada nueva transacción escribe `registry.sequence` y `registry.tsv` antes de marcar la instantánea como `completed`. El bloqueo de despliegue serializa la asignación de secuencias. Una reversión o recuperación nunca aporta un registro de instalación. Una operación sin cambios no crea instantánea ni registro. Las instantáneas existentes sin diario no se adoptan automáticamente.

Cada diario de despliegue contiene campos separados por tabuladores: módulo, componente, destino relativo a HOME, tipo anterior, permisos anteriores (`-` si no existía), SHA-256 instalado y permisos instalados. Los bytes y permisos originales se conservan en la primera instantánea registrada; los diarios de despliegue confirmados posteriores solo actualizan el hash y los permisos instalados esperados. La información de versión permanece en `metadata.conf` de la instantánea. Los directorios creados y los diarios de caché de Bat permanecen en sus respectivas instantáneas. No elimines estas instantáneas: el registro depende de ellas.

## Estado e índice

```bash
./scripts/registry-status.sh
./scripts/registry-status.sh --index
```

El segundo comando muestra el índice TSV de nueve columnas: módulo, componente, destino, tipo original, permisos originales, hash instalado, permisos instalados, primera instantánea y última instantánea. Los estados son `managed`, `modified`, `missing` y `conflict`. Los archivos preexistentes idénticos no se incorporan al registro como propios. Un cambio manual de un archivo registrado se informa como desviación, sin reescribir el historial. Ambas consultas son de solo lectura y rechazan despliegues concurrentes y transacciones sin resolver.

## Ciclo de vida y procedencia

El registro admite la desinstalación transaccional y su reversión. Un registro `removed` solo se procesa al reconstruir el índice si corresponde a una transacción de desinstalación completada y coincide con un registro activo anterior y el archivo capturado. Las instalaciones posteriores inician un nuevo ciclo de gestión. La reversión de la última desinstalación completada confirma una nueva entrada normal del registro; consulta [Desinstalación](UNINSTALLATION.md).

Un primer registro tras actualizar una versión antigua de Graphite puede referirse a un archivo ya instalado por esa versión; no demuestra que sea el original anterior a Graphite. La adopción histórica explícita utiliza instantáneas antiguas elegibles y excluye las rutas que hayan estado registradas alguna vez, incluidas las eliminadas. Consulta [Adopción histórica](HISTORICAL_ADOPTION.md).

La aplicación de la restauración genérica se bloquea cuando existe algún diario de registro confirmado. Deben conservarse las instantáneas existentes. No se garantiza la persistencia tras un corte de alimentación ni la protección contra procesos ajenos que editen HOME. La desinstalación no elimina directorios ni paquetes.
