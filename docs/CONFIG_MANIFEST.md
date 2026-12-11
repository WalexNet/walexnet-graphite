# Configuration manifest

**English** | [Español](es/CONFIG_MANIFEST.md)

## Format and inventory

`configs/manifest.tsv` maps seven fields: module, component, alternative executables (pipe-separated), source relative to `configs/`, destination relative to HOME, mode and status.

```bash
./scripts/plan-configs.sh --modules core,terminal,editors
```

This command prints a read-only inventory. `candidate` means an executable is currently found; `missing-command` does not mean the package cannot be installed later. Desktop entries are explicit and a graphical session is required for candidate status. Manual and experimental entries are not deployment candidates.

## Deployment boundaries

The inventory is not an installer. It creates no files in HOME and performs no package operations. It does not itself verify destination symlinks, backup allowlists or arbitrary XDG paths. Deployment must use the preflight and transaction mechanisms rather than copying directly from the manifest. The backup allowlist narrowly authorizes Bat, XFCE Terminal and Kate theme paths alongside existing entries. Custom XDG roots remain unsupported for deployment.

Lazarus uses the conventional `~/.lazarus` directory; other primary configuration paths are not inferred. Bat cache, transient prompt dependency and Fastfetch logo selection are handled as installation actions. Conky is never started by the manifest. No DMS or Hyprland files are listed.

## Kate theme

| Field | Value |
|---|---|
| Module | `desktop` |
| Component | `kate` |
| Executable | `kate` |
| Source | `kate/walexnet-graphite.theme` |
| Destination | `.local/share/org.kde.syntax-highlighting/themes/walexnet-graphite.theme` |
| Mode | `644` |
| Status | `ready` |

Only the Graphite theme file is authorized, not the entire directory or personal Kate or KDE settings.

## Related documentation

- [Configuration preflight](CONFIG_PREFLIGHT.md)
- [Installation actions](INSTALL_ACTIONS.md)
- [Configuration transactions](CONFIG_TRANSACTION.md)
