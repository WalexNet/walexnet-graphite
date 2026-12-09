# WalexNET Graphite — Development

**English** | [Español](es/DEVELOPMENT.md)

## Working on the project

Use a regular user account. Work on `develop`, keep changes focused and review the [project scope](SCOPE.md) before adding functionality. Graphite is not an operating system optimization toolkit.

Read [the repository instructions](../AGENTS.md) and [contribution guide](../CONTRIBUTING.md) before changing code.

## Configuration and application integration

- Keep portable configuration sources under `configs/` and use `configs/manifest.tsv` for deployment mappings. Do not copy personal settings into the repository.
- Keep the canonical Starship prompt in `configs/starship/starship.toml`; regenerate both variants after changing it and commit them together.

```bash
./scripts/generate-starship.sh
```

- Preserve the common background of optional Starship modules to avoid repeated separators. Initialize `zsh-transient-prompt` after Starship.
- Preserve Fastfetch RGB ANSI formatting, including the `#` prefix where used, 12-character labels and `display.key.width=0`. SSH sessions may not detect the local desktop, window manager or font.
- XFCE Terminal settings may be managed by Xfconf; do not assume that editing `terminalrc` alone changes a running session. Graphite distributes an application color scheme, not desktop settings.
- Conky Classic and Minimal are manual or experimental configurations; Graphite does not start Conky or modify desktop autostart entries.

## Manual editor checks

Start Lazarus once and verify FPC, Make and fonts. Select the WalexNET Graphite source-editor scheme and check its actual displayed name in the IDE. In Geany, select the supplied Graphite scheme. The original workstation used JetBrainsMono Nerd Font Mono 10, a 100-column margin, UTF-8 and four-space indentation. These are optional manual preferences, not installer requirements. The original integrated terminal used Zsh and foreground/background colors `#d8dee9` / `#171b22`. Do not rebuild Lazarus or enable AnchorDocking just to apply a color scheme.

## Historical reference environment

The initial workstation used Lazarus 4.0, FPC 3.2.2, Geany 2.1, Python 3.13.5, GCC 14.2.0, Git 2.47.3, Fastfetch 2.45.0 and XFCE Terminal 1.1.4. These are historical observations, not pinned dependencies or minimum supported versions.

## Verification

```bash
bash -n install.sh
bash -n uninstall.sh
./tests/test-integration-real.sh
```

Run the complete regression suite as well; see [integration testing](INTEGRATION_TESTING.md). Use trusted executables and isolated test environments. Update English and Spanish documentation together. Do not claim compatibility based on a test that skipped the relevant application.
