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

## Instalación completa

Utiliza el menú interactivo o selecciona directamente un perfil. Ejecuta como usuario normal; necesitarás acceso a sudo si hay que instalar paquetes. Se necesita conexión a Internet para descargar paquetes o fuentes que falten.

```bash
./install.sh
./install.sh --profile workstation --full-plan
./install.sh --profile workstation --full
```

Son alternativas: el menú permite lanzar la misma simulación e instalación. La simulación completa cubre los paquetes, no todas las acciones posteriores de configuración. Los perfiles gráficos incluyen los módulos de redes y escritorio; el servidor incluye redes sin aplicaciones gráficas. Free Pascal y Lazarus quedan excluidos. Se solicitan los paquetes opcionales disponibles; la ausencia de paquetes obligatorios detiene la instalación y la ausencia de ejecutables principales puede detener la comprobación final. No se añaden repositorios externos automáticamente.

Las fases son paquetes, despliegue transaccional, enlaces bat/fd, fuentes locales del usuario (no en servidores), verificación de ejecutables y shell de inicio. Cada fase que modifica el entorno requiere consentimiento cuando corresponde. Un fallo posterior no revierte fases ya completadas. Zsh puede requerir tu contraseña mediante chsh. Cierra toda la sesión gráfica o SSH y vuelve a entrar antes de probar los atajos. El perfil seleccionado se registra en `~/.config/zsh/graphite-profile`; las preferencias explícitas de Starship tienen prioridad.

Fontconfig reutiliza una Nerd Font Mono compatible o instala JetBrainsMono Nerd Font Mono 3.4.0. Selecciona la familia indicada en tu terminal si es necesario; no se modifican las preferencias del escritorio. El menú sigue el idioma del sistema y admite `GRAPHITE_LANG=es` o `GRAPHITE_LANG=en`; algunos diagnósticos internos pueden permanecer en inglés.

En Kitty, utiliza el archivo personal `~/.config/kitty/local.conf` (no gestionado por Graphite) para establecer `font_family` con la familia detectada. En XFCE Terminal, selecciona la familia en las preferencias del terminal. El esquema de colores suministrado no configura la fuente. No se modifican alias globales de fuentes ni preferencias del escritorio.

Para consultar o eliminar archivos gestionados, consulta [desinstalación](UNINSTALLATION.md). Las secciones siguientes describen el procedimiento granular, no pasos obligatorios tras la instalación completa.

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

### Tema de Kate

Instala Kate por separado si no está disponible. Con una sesión gráfica, revisa el plan del módulo desktop y confirma el despliegue solo si todos los cambios son adecuados:

```bash
./install.sh --profile workstation --modules desktop --dry-run
./install.sh --profile workstation --modules desktop --apply
```

El tema se guarda en `~/.local/share/org.kde.syntax-highlighting/themes/walexnet-graphite.theme`. Selecciona WalexNET Graphite en los ajustes de temas de color de Kate. Reinicia Kate si no aparece. Graphite no cambia `katerc`, los complementos ni el tema activo. Un archivo idéntico no gestionado se conserva sin asumir su propiedad; la adopción histórica exige procedencia válida.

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

Consulta [Configuración local](LOCAL_CONFIGURATION.md).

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

El ejemplo por módulos es una alternativa a la desinstalación completa. Consulta [Desinstalación](UNINSTALLATION.md) para conocer el comportamiento del registro, la gestión de conflictos y los procedimientos de restauración.

## Documentación adicional

- [Compatibilidad](COMPATIBILITY.md)
- [Alcance del proyecto](SCOPE.md)
- [Instalación de paquetes](PACKAGE_INSTALLATION.md)
- [Transacciones de configuración](CONFIG_TRANSACTION.md)
- [Registro de instalación](INSTALLATION_REGISTRY.md)
- [Adopción de instalaciones históricas](HISTORICAL_ADOPTION.md)
