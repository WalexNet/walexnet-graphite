# WalexNET Graphite — Instrucciones del repositorio

[English](AGENTS.md) | **Español**

## Alcance e invariantes

Consulta el [alcance del proyecto](docs/es/SCOPE.md) antes de modificar el comportamiento. Graphite gestiona configuraciones de aplicaciones y dependencias solicitadas explícitamente, no la optimización del sistema. Nunca automatices cambios de servicios, kernel, swap, firewall, escritorio o compositor. Ejecuta como usuario sin privilegios; la elevación se limita a operaciones explícitas del gestor de paquetes. La planificación es el modo predeterminado; el despliegue y la desinstalación requieren confirmación explícita. Separa las operaciones de paquetes de las transacciones de configuración. La instalación completa también puede instalar fuentes locales del usuario y cambiar su shell de inicio mediante chsh sin privilegios y con confirmación explícita. Registra estas operaciones por separado; la reversión de configuraciones no las revierte.

## Arquitectura

- `install.sh`, `uninstall.sh`: puntos de entrada públicos.
- `distros/`: adaptadores APT y Pacman; `profiles/`, `modules/`: selección de componentes y dependencias.
- `configs/manifest.tsv`: asignaciones declarativas de despliegue; `configs/`: fuentes portables. Las entradas manuales y experimentales no deben convertirse en destinos de despliegue automático.
- `lib/`: lógica de detección, planificación de paquetes, manifiesto, preflight, acciones, copias, transacciones, caché, registro, adopción y desinstalación. Consulta las implementaciones reales antes de modificar interfaces.
- `scripts/`: planificación, diagnóstico, recuperación, exportación y otras utilidades de operación.
- `tests/`: cobertura de regresión e integración; `vendor/`: archivos de terceros fijados a una versión y licencias originales; `assets/`: identidad visual.

### Responsabilidades de las bibliotecas

| Biblioteca | Responsabilidad |
|---|---|
| `lib/actions.sh` | Planificación explícita de acciones y comprobación de terceros; selección del ejecutable Bat. |
| `lib/adoption.sh` | Planificación de adopción histórica y procedencia de diarios; sin escrituras de configuración en HOME. |
| `lib/backup.sh` | Rutas autorizadas, comprobaciones de directorios seguros e instantáneas de configuración. |
| `lib/cache.sh` | Validación del destino de caché de Bat, diario de publicación y conservación de archivos reemplazados. |
| `lib/common.sh` | Raíz del repositorio, versión, simulación predeterminada y utilidades comunes. |
| `lib/config.sh` | Despliegue validado de archivos de configuración; depende de common y backup. |
| `lib/detect.sh` | Detección del sistema y distribución, incluida la identidad MX. |
| `lib/manifest.sh` | Inventario de solo lectura y validación de asignaciones declarativas. |
| `lib/modules.sh` | Selección de módulos disponibles y listas de paquetes obligatorios/opcionales. |
| `lib/packages.sh` | Abstracción de paquetes y selección de adaptadores APT/Pacman. |
| `lib/preflight.sh` | Validación previa de candidatos de solo lectura mediante manifest, config, backup y actions. |
| `lib/profiles.sh` | Validación y carga de perfiles de instalación. |
| `lib/registry.sh` | Reconstrucción de diarios confirmados e índice persistente del registro por secuencia. |
| `lib/transaction.sh` | Planificación transaccional compartida y coordinación con cache y registry. |
| `lib/undo-uninstall.sh` | Planificación de reversión de la última desinstalación confirmada, comprobando bytes y permisos previos. |
| `lib/uninstall.sh` | Planificación de desinstalación de solo lectura basada en el registro y desinstalación transaccional. |

Los módulos públicos son `core`, `terminal`, `editors`, `development`, `networking` y `desktop`. No reintroduzcas `system` como módulo público por aparecer en una validación histórica del manifiesto. Revisa la implementación completa antes de modificar contratos internos.

Bibliotecas adicionales: `lib/full.sh` coordina la selección completa de perfil y la verificación de dependencias; `lib/compatibility.sh` gestiona enlaces de comandos; `lib/fonts.sh` gestiona el paquete de fuentes fijado; `lib/shell.sh` gestiona la shell de inicio; `lib/language.sh` proporciona la selección de idioma compartida; `lib/menu.sh` controla las opciones interactivas y la presentación bilingüe. Mantén sus registros de propiedad separados de los diarios de configuración. El menú es de solo lectura hasta elegir y confirmar una acción. Conserva las preferencias explícitas de Starship y los marcadores de perfil. No modifiques las fuentes globales del escritorio.

## Normas de seguridad

Conserva la validación de rutas, listas de destinos autorizados para copias, comprobaciones de propietario y permisos, restricciones de enlaces simbólicos, diarios de transacción y bloqueos. Nunca omitas el preflight ni escribas fuera de los destinos autorizados. Captura los originales antes de escribir; conserva la reversión y recuperación. No sobrescribas silenciosamente archivos registrados modificados, elimines instantáneas ni reescribas el historial del registro. Mantén la conciliación de caché de Bat dentro de la transacción correspondiente. No prometas protección frente a escrituras externas concurrentes o cortes eléctricos. Mantén los ajustes personales, estado de editores, credenciales y exportaciones fuera de Git. No amplíes el soporte XDG ni la detección de ejecutables externos sin diseño explícito y pruebas.

## Flujo de cambios

Trabaja en `develop`; mantén los commits acotados. Inspecciona el código afectado, documenta el cambio previsto, implementa el cambio coherente más pequeño y añade cobertura de regresión. Sincroniza la fuente canónica de Starship y sus variantes generadas. Conserva los avisos de licencia de terceros y actualiza deliberadamente las sumas cuando cambie el contenido de origen fijado. No ejecutes pruebas destructivas sobre el HOME real ni publiques cambios sin autorización explícita.

## Pruebas

Comprueba la sintaxis de los scripts Bash modificados y ejecuta las pruebas pertinentes; ejecuta la suite completa antes de publicar. Utiliza un usuario sin privilegios y entornos HOME aislados. Informa de fallos, omisiones, distribución/versión y commit comprobados. No modifiques pruebas únicamente para ocultar fallos.

```bash
bash -c 'set -e; for test in tests/test-*.sh; do bash "$test"; done'
```

## Documentación y versiones

Mantén equivalentes la documentación inglesa y española, incluidos los ejemplos de comandos. Utiliza `README.md` / `README.es.md`, `docs/` / `docs/es/` y los archivos de políticas equivalentes en la raíz. Mantén válidos los enlaces. Conserva los textos legales originales. Actualiza ambos historiales de cambios cuando cambie la funcionalidad. No modifiques VERSION, crees etiquetas de publicación ni hagas push sin autorización explícita. Consulta [desarrollo](docs/es/DEVELOPMENT.md) y [contribución](CONTRIBUTING.es.md).
