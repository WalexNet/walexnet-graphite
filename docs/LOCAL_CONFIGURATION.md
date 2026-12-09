# Local configuration and prompt variants

**English** | [Español](es/LOCAL_CONFIGURATION.md)

Graphite manages the base configuration, not `~/.config/zsh/local.zsh`,
`aliases.local.zsh`, `~/.config/kitty/local.conf` or personal Kitty sessions.
Kitty loads its optional local file through `globinclude` after the theme.
Zsh reads personal settings before initializing Starship and plugins.

The canonical prompt is `configs/starship/starship.toml`. Run
`scripts/generate-starship.sh` after changing it; commit both generated variants.
Zsh selects workstation (default), server (Debian), or lightweight (MX Linux)
using the distribution ID. This is a distribution heuristic, not hardware detection.
Override it in `local.zsh` with `GRAPHITE_VARIANT=workstation`, `server` or
`lightweight`. An existing `STARSHIP_CONFIG` takes precedence; for a custom
prompt set `TRANSIENT_PROMPT_TRANSIENT_PROMPT` explicitly if desired.
The variant files are managed through the regular manifest and snapshots.
