# Configuración local y variantes del prompt

[English](../LOCAL_CONFIGURATION.md) | **Español**

Graphite gestiona la configuración base, pero no `~/.config/zsh/local.zsh`,
`aliases.local.zsh`, `~/.config/kitty/local.conf` ni las sesiones personales de Kitty.
Kitty carga su archivo local opcional mediante `globinclude` después del tema.
Zsh lee los ajustes personales antes de inicializar Starship y los plugins.

El prompt de referencia es `configs/starship/starship.toml`. Ejecuta
`scripts/generate-starship.sh` después de modificarlo e incluye las dos variantes
generadas en el commit. Zsh selecciona workstation (predeterminada), server (Debian)
o lightweight (MX Linux) según el identificador de distribución. Es una heurística
basada en la distribución, no una detección del hardware.
Puedes cambiarla en `local.zsh` con `GRAPHITE_VARIANT=workstation`, `server` o
`lightweight`. Una variable `STARSHIP_CONFIG` existente tiene prioridad; para un
prompt personalizado, define explícitamente `TRANSIENT_PROMPT_TRANSIENT_PROMPT`
si lo deseas. Los archivos de variantes se gestionan mediante el manifiesto y
las instantáneas habituales.
