# WalexNET Graphite

A modular Linux configuration toolkit for terminal productivity, development environments and a consistent visual identity.

WalexNET Graphite brings together shell configurations, terminal tools, editor themes and application color schemes in a portable, modular and recoverable installation system.

Originally developed for a lightweight Linux workstation, the project has evolved into an independent configuration toolkit for Debian-based and Arch-based distributions.

## Features

- Modular installation architecture.
- Distribution and environment detection.
- Configurable installation profiles.
- Shared Graphite color palette.
- Shell aliases, functions and keyboard shortcuts.
- Terminal productivity tools.
- Editor configuration and syntax highlighting.
- Required and optional dependency management.
- Dry-run and isolated sandbox deployment.
- Transactional configuration installation.
- Persistent installation registry.
- Configuration backups and restoration.
- Transactional uninstallation.
- Adoption of existing Graphite installations.
- Automated compatibility and integration tests.
- Manifest-based configuration export.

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
| Lazarus | Source editor color scheme |
| Conky | Manual and experimental configurations |

## Distribution compatibility

WalexNET Graphite provides package management backends for:

- Debian-based distributions using APT.
- Arch-based distributions using Pacman.

The primary development and validation environments are Manjaro, Debian and MX Linux.

See [Compatibility](docs/COMPATIBILITY.md) for distribution-specific information and validation status.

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

Run all Graphite commands as a regular user.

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

On Arch-based distributions, package installation may involve a full system upgrade through Pacman. Package manager changes are not covered by Graphite configuration rollback.

### Test configuration deployment

```bash
./install.sh --profile workstation --sandbox
```

The sandbox deploys configurations into a temporary HOME without modifying the user's actual configuration.

### Apply configurations

```bash
./install.sh --profile workstation --apply
```

Configuration deployment requires explicit interactive confirmation.

The apply mode does not install packages.

### Include graphical applications

```bash
./install.sh --profile workstation --modules desktop --dry-run
```

## Configuration safety

Planning is the default execution mode.

Graphite separates package installation from configuration deployment. Configuration changes are validated before deployment and managed through its transaction and installation registry mechanisms.

The project includes functionality for:

- Configuration backups.
- Transaction recovery.
- Installation tracking.
- Uninstallation planning.
- Configuration restoration.
- Historical installation adoption.

Package installation and package manager updates are outside the configuration transaction rollback mechanism.

## Project scope

WalexNET Graphite focuses on application configuration, terminal productivity and development environments.

It does not perform operating system optimization or general system maintenance.

Graphite does not modify system services, kernel parameters, swap configuration, boot settings, firewall rules or desktop environment configuration.

DMS, Hyprland, KDE Plasma and XFCE remain outside the project's configuration scope.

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
└── VERSION
```

## Documentation

- [Installation](docs/INSTALLATION.md)
- [Compatibility](docs/COMPATIBILITY.md)
- [Project scope](docs/SCOPE.md)
- [Local configuration](docs/LOCAL_CONFIGURATION.md)
- [Package installation](docs/PACKAGE_INSTALLATION.md)
- [Configuration manifest](docs/CONFIG_MANIFEST.md)
- [Configuration preflight](docs/CONFIG_PREFLIGHT.md)
- [Configuration transactions](docs/CONFIG_TRANSACTION.md)
- [Installation registry](docs/INSTALLATION_REGISTRY.md)
- [Historical installation adoption](docs/HISTORICAL_ADOPTION.md)
- [Uninstallation](docs/UNINSTALLATION.md)
- [Integration testing](docs/INTEGRATION_TESTING.md)
- [Development](docs/DEVELOPMENT.md)
- [Third-party components](docs/THIRD_PARTY.md)
- [Changelog](docs/CHANGELOG.md)
- [Configuration export](docs/CONFIG_EXPORT.md)

## Development status

WalexNET Graphite 2.0.0 is currently under development.

Final distribution compatibility and installation lifecycle validation are in progress.

## License

WalexNET Graphite is distributed under the GNU General Public License v3.0 or later.

Third-party components retain their respective licenses.

See [LICENSE](LICENSE) and [Third-party components](docs/THIRD_PARTY.md).

## Author

WalexNET

Copyright © 2026 WalexNET.
