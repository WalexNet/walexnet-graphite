<div align="center">
  <img src="assets/walexnet-graphite.svg" alt="WalexNET Graphite GNU/Linux" width="180">
  <h1>WalexNET Graphite</h1>
  <p>A modular Linux configuration toolkit for terminal productivity and development environments.</p>
  <p><strong>English</strong> | <a href="README.es.md">Español</a></p>
  <p><code>2.0.1</code> · <a href="LICENSE">GPL-3.0-or-later</a> · Debian / APT · Arch / Pacman</p>
</div>

WalexNET Graphite brings together shell configurations, terminal tools, editor themes and application color schemes in a portable, modular and recoverable installation system. Originally developed for a lightweight Linux workstation, it has evolved into an independent configuration toolkit for Debian-based and Arch-based distributions.

## Features

- Modular installation architecture, environment detection and configurable profiles.
- Shared Graphite color palette, shell aliases, functions and keyboard shortcuts.
- Terminal productivity tools, editor configuration and syntax highlighting.
- Required and optional dependency management.
- Dry-run planning and isolated sandbox deployment.
- Transactional configuration installation and uninstallation.
- Persistent installation registry, configuration backups and restoration.
- Adoption of existing Graphite installations.
- Manifest-based configuration export.
- Automated compatibility and integration tests.

## Applications

| Application | Integration |
|---|---|
| Zsh | Shell configuration, aliases, functions and keybindings |
| Starship | Customized prompt and profile variants |
| eza | Directory listing integration |
| bat | Graphite syntax highlighting theme |
| fd | File discovery integration |
| fzf | Interactive search and previews |
| zoxide | Directory navigation |
| Fastfetch | Custom configuration and Graphite logo |
| Kitty | Terminal configuration and color scheme |
| XFCE Terminal | Graphite color scheme |
| Micro | Editor configuration, keybindings and theme |
| Vim | Editor configuration and color scheme |
| Geany | Editor color scheme |
| Kate | Color and syntax highlighting theme |
| Lazarus | Source editor color scheme |
| Conky | Manual and experimental configurations |

## Distribution compatibility

Graphite provides package management backends for Debian-based distributions using APT and Arch-based distributions using Pacman. The primary development and validation environments are Manjaro, Debian and MX Linux.

See [Compatibility](docs/COMPATIBILITY.md) for distribution-specific information and validation status. Backend support does not imply that every derivative has been tested.

## Installation profiles

| Profile | Purpose |
|---|---|
| `lightweight` | Development environments on computers with limited resources |
| `workstation` | General development and administration workstations |
| `server` | Headless systems and remote terminal sessions |

Graphite recommends a profile based on the detected graphical session and available RAM. Profiles can also be selected explicitly.

## Modules

| Module | Description |
|---|---|
| `core` | Basic command-line tools |
| `terminal` | Shell configuration and terminal productivity |
| `editors` | Micro and Vim configurations |
| `development` | Development tools and compilers |
| `networking` | Network administration tools |
| `desktop` | Optional graphical applications and themes |

Modules can be selected independently or combined with an installation profile.

## Getting started

Run all Graphite commands from the repository root as a regular user. Do not run the installer as root. Elevated privileges may be requested for explicit package installation through the distribution package manager.

### Quick installation

Run the interactive menu and choose desktop, lightweight or server. Options 4–6 preview dependencies, 7 shows status and 8 starts uninstallation. Confirm each requested change.

```bash
./install.sh
```

For direct use, preview first and then install:

```bash
./install.sh --profile workstation --full-plan
./install.sh --profile workstation --full
```

Full mode includes available optional dependencies, excludes Free Pascal and Lazarus, deploys configurations, creates missing bat/fd compatibility links, installs or reuses a Nerd Font for desktop profiles and offers to set Zsh as the login shell. Close the entire graphical or SSH session and log back in. If symbols are missing, select the reported font in your terminal preferences. The menu follows the locale; `GRAPHITE_LANG=es` or `GRAPHITE_LANG=en` overrides it. Some diagnostics remain in English. See [installation](docs/INSTALLATION.md) for requirements and recovery boundaries.

### System detection

```bash
./install.sh --detect
```

### Available profiles and modules

```bash
./install.sh --list-profiles
./install.sh --list-modules
```

### Preview an installation

```bash
./install.sh --profile workstation --dry-run
```

### Select individual modules

```bash
./install.sh --modules terminal,editors --dry-run
```

### Preview dependency installation

```bash
./install.sh --profile workstation --package-plan
```

### Install required dependencies

```bash
./install.sh --profile workstation --install-packages
```

Optional dependencies can be explicitly included:

```bash
./install.sh --profile workstation --install-packages --with-optional
```

> On Arch-based distributions, package installation may involve a full system upgrade through Pacman. Package manager changes are not covered by Graphite configuration rollback.

### Test configuration deployment

```bash
./install.sh --profile workstation --sandbox
```

The sandbox deploys configurations into a temporary HOME without modifying the user's actual configuration.

### Apply configurations

```bash
./install.sh --profile workstation --apply
```

Configuration deployment requires explicit interactive confirmation. Apply mode does not install packages.

### Include graphical applications

```bash
./install.sh --profile workstation --modules desktop --dry-run
```

See [Installation](docs/INSTALLATION.md) for the full installation procedure and [Uninstallation](docs/UNINSTALLATION.md) for removal and restoration instructions.

## Configuration safety

Planning is the default execution mode. Graphite separates package installation from configuration deployment. Configuration changes are validated before deployment and managed through its transaction and installation registry mechanisms.

The project includes functionality for:

- Configuration backups.
- Transaction recovery.
- Installation tracking.
- Uninstallation planning.
- Configuration restoration.
- Historical installation adoption.

Package installation and package manager updates are outside the configuration transaction rollback mechanism.

## Project scope

WalexNET Graphite focuses on application configuration, terminal productivity and development environments. It does not perform operating system optimization or general system maintenance.

Graphite does not modify system services, kernel parameters, swap configuration, boot settings, firewall rules or desktop environment configuration. DMS, Hyprland, KDE Plasma and XFCE remain outside the project's configuration scope; the optional XFCE Terminal theme is an application-level integration.

See [Project Scope](docs/SCOPE.md).

## Project structure

```text
walexnet-graphite/
├── assets/
├── configs/
├── distros/
├── docs/
├── lib/
├── modules/
├── profiles/
├── scripts/
├── tests/
├── vendor/
├── install.sh
├── uninstall.sh
├── LICENSE
├── README.md
├── README.es.md
└── VERSION
```

## Documentation

See the [complete documentation index](docs/INDEX.md).

### User guides

- [Installation](docs/INSTALLATION.md)
- [Compatibility](docs/COMPATIBILITY.md)
- [Package installation](docs/PACKAGE_INSTALLATION.md)
- [Local configuration](docs/LOCAL_CONFIGURATION.md)
- [Uninstallation](docs/UNINSTALLATION.md)
- [Configuration export](docs/CONFIG_EXPORT.md)
- [Historical installation adoption](docs/HISTORICAL_ADOPTION.md)

### Architecture and development

- [Project scope](docs/SCOPE.md)
- [Configuration manifest](docs/CONFIG_MANIFEST.md)
- [Configuration preflight](docs/CONFIG_PREFLIGHT.md)
- [Installation actions](docs/INSTALL_ACTIONS.md)
- [Configuration transactions](docs/CONFIG_TRANSACTION.md)
- [Installation registry](docs/INSTALLATION_REGISTRY.md)
- [Integration testing](docs/INTEGRATION_TESTING.md)
- [Development](docs/DEVELOPMENT.md)

### Release and licensing

- [Changelog](docs/CHANGELOG.md)
- [Third-party components](docs/THIRD_PARTY.md)

## Development status

WalexNET Graphite 2.0.1 is the stable release. Kate integration is being prepared for the unreleased 2.1.0 version. VERSION remains at 2.0.1. On 11 December 2026, 30/30 regression scripts passed on Manjaro without failures or skips. Validation of this integration on MX Linux and Debian Server remains pending.

## License

WalexNET Graphite is distributed under the GNU General Public License v3.0 or later. Third-party components retain their respective licenses.

See [LICENSE](LICENSE) and [Third-party components](docs/THIRD_PARTY.md).

## Author

WalexNET

Copyright © 2026 WalexNET.
