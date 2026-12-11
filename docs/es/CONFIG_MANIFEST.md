# Manifiesto de configuración

[English](../CONFIG_MANIFEST.md) | **Español**

## Formato e inventario

`configs/manifest.tsv` relaciona siete campos: módulo, componente, ejecutables alternativos (separados por barras verticales), origen relativo a `configs/`, destino relativo a HOME, permisos y estado.

```bash
./scripts/plan-configs.sh --modules core,terminal,editors
```

Este comando muestra un inventario de solo lectura. `candidate` significa que se encuentra un ejecutable; `missing-command` no significa que el paquete no pueda instalarse después. Las entradas de escritorio son explícitas y requieren una sesión gráfica para obtener el estado `candidate`. Las entradas manuales y experimentales no son candidatas al despliegue.

## Límites del despliegue

El inventario no es un instalador. No crea archivos en HOME ni realiza operaciones de paquetes. No verifica por sí mismo los enlaces simbólicos de destino, las listas de rutas autorizadas para copias de seguridad ni rutas XDG arbitrarias. El despliegue debe utilizar los mecanismos de validación previa y transacciones, en lugar de copiar directamente desde el manifiesto. La lista de rutas autorizadas incluye de forma restrictiva los temas de Bat, XFCE Terminal y Kate junto con las entradas existentes. Las raíces XDG personalizadas siguen sin admitirse para el despliegue.

Lazarus utiliza el directorio convencional `~/.lazarus`; no se deducen otras rutas principales de configuración. La caché de Bat, la dependencia del prompt transitorio y la selección del logotipo de Fastfetch se gestionan como acciones de instalación. El manifiesto nunca inicia Conky. No contiene archivos de DMS ni Hyprland.

## Tema de Kate

| Campo | Valor |
|---|---|
| Módulo | `desktop` |
| Componente | `kate` |
| Ejecutable | `kate` |
| Origen | `kate/walexnet-graphite.theme` |
| Destino | `.local/share/org.kde.syntax-highlighting/themes/walexnet-graphite.theme` |
| Permisos | `644` |
| Estado | `ready` |

Solo se autoriza el archivo del tema Graphite, no el directorio completo ni los ajustes personales de Kate o KDE.

## Documentación relacionada

- [Validación previa](CONFIG_PREFLIGHT.md)
- [Acciones de instalación](INSTALL_ACTIONS.md)
- [Transacciones de configuración](CONFIG_TRANSACTION.md)
