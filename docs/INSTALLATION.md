# WalexNET Graphite — Installation

**English** | [Español](es/INSTALLATION.md) · [README](../README.md)

## Requirements

- A Debian-based or Arch-based Linux distribution.
- Bash.
- A regular, non-root user account.
- Access to the distribution package manager when installing dependencies.
- An interactive terminal for configuration deployment and package installation.

A compatible Nerd Font is recommended for correct rendering of terminal symbols and prompt decorations.

Run the following commands from the root of the Graphite repository. Do not run the installer as root or prefix it with `sudo`.

## Complete installation

Use the interactive menu or select a profile directly. Run as your normal user; sudo access is needed if packages must be installed. Internet access is needed for missing packages or a font download.

```bash
./install.sh
./install.sh --profile workstation --full-plan
./install.sh --profile workstation --full
```

These are alternatives: the menu can launch the same preview and installation. The full preview covers packages, not every subsequent configuration action. Desktop profiles include networking and desktop modules; the server includes networking without graphical applications. Free Pascal and Lazarus are excluded. Available optional packages are requested; missing required packages stop installation, and missing key executables can stop the final verification. No external repositories are added automatically.

The phases are packages, transactional configuration deployment, bat/fd links, user-local fonts (not on servers), executable verification and login shell. Each modifying phase requires consent where applicable. A later failure does not roll back earlier completed phases. Zsh may request your password through chsh. Log out of the entire desktop or SSH session and log in again before testing shortcuts. The selected profile is recorded in `~/.config/zsh/graphite-profile`; explicit Starship preferences take precedence.

Fontconfig reuses a compatible Nerd Font Mono or installs JetBrainsMono Nerd Font Mono 3.4.0. Select the reported family in your terminal if necessary; existing desktop preferences are not modified. Menu language follows the locale and can be overridden with `GRAPHITE_LANG=es` or `GRAPHITE_LANG=en`; low-level diagnostics may remain in English.

For Kitty, use the personal `~/.config/kitty/local.conf` (not managed by Graphite) to set `font_family` to the detected family. In XFCE Terminal, select the family in the terminal preferences. The supplied XFCE color scheme does not set the font. No global font alias or desktop setting is changed.

To inspect or remove managed files, see [uninstallation](UNINSTALLATION.md). The following sections describe the granular workflow rather than mandatory steps after full installation.

## System detection

```bash
./install.sh --detect
```

Graphite detects the distribution, package manager, hardware resources and graphical environment. Detection is read-only and does not modify the operating system.

## Installation profiles

```bash
./install.sh --list-profiles
```

Available profiles:

- `lightweight`: lightweight development environment.
- `workstation`: general development workstation.
- `server`: headless server environment.

## Available modules

```bash
./install.sh --list-modules
```

Modules can be selected independently or combined with a profile. The following walkthrough uses `workstation` as an example.

## Step 1 — Preview required packages

```bash
./install.sh --profile workstation --package-plan
```

To include optional dependencies:

```bash
./install.sh --profile workstation --package-plan --with-optional
```

Review package availability before proceeding. See [Package Installation](PACKAGE_INSTALLATION.md).

## Step 2 — Install dependencies

```bash
./install.sh --profile workstation --install-packages
```

Optional dependencies require explicit selection:

```bash
./install.sh --profile workstation --install-packages --with-optional
```

Choose the appropriate variant; running both is not necessary. Graphite requests confirmation before package installation.

On Arch-based distributions, Pacman may perform a full system upgrade. Package manager changes are not covered by Graphite configuration snapshots or rollback. Package maintainer scripts may also modify system files or services.

## Step 3 — Preview configuration deployment

```bash
./install.sh --profile workstation --dry-run
```

The installer evaluates the selected modules, available applications, configuration manifest and deployment preflight checks. No configuration files or packages are modified. Planning is the default execution mode.

## Step 4 — Test isolated deployment

```bash
./install.sh --profile workstation --sandbox
```

The sandbox deploys selected configurations into a temporary environment without modifying the user's actual HOME. It is a configuration deployment test, not a package installation or a complete operating system sandbox.

## Step 5 — Apply configurations

```bash
./install.sh --profile workstation --apply
```

Configuration deployment requires interactive confirmation. Existing managed files are protected through the transaction and backup mechanisms. Installation records are stored in the persistent Graphite registry.

The apply mode never installs packages. Review the plan before confirming, and repeat the dry-run if dependencies or local configurations have changed.

## Graphical applications

The desktop module can be added explicitly:

```bash
./install.sh --profile workstation --modules desktop --dry-run
```

Review the plan before applying:

```bash
./install.sh --profile workstation --modules desktop --apply
```

Graphite does not modify desktop environments or compositors. Install missing dependencies separately if required.

### Kate theme

Install Kate separately if unavailable. In a graphical session, review the desktop module plan and confirm deployment only if all changes are appropriate:

```bash
./install.sh --profile workstation --modules desktop --dry-run
./install.sh --profile workstation --modules desktop --apply
```

The theme is stored at `~/.local/share/org.kde.syntax-highlighting/themes/walexnet-graphite.theme`. Select WalexNET Graphite in Kate color theme settings. Restart Kate if it does not appear. Graphite does not change `katerc`, plugins or the active theme. An identical unmanaged file is preserved without acquiring ownership; historical adoption requires valid provenance.

## Server installation

```bash
./install.sh --profile server --package-plan
./install.sh --profile server --install-packages
./install.sh --profile server --dry-run
./install.sh --profile server --apply
```

Review each stage before continuing. A graphical terminal emulator is not required for headless installations.

## Local customization

Personal settings should remain separate from managed Graphite configurations.

See [Local Configuration](LOCAL_CONFIGURATION.md).

## Uninstallation

Inspect the installation registry:

```bash
./uninstall.sh --status
```

Preview uninstallation:

```bash
./uninstall.sh --dry-run
```

Apply uninstallation:

```bash
./uninstall.sh --apply
```

Uninstallation requires interactive confirmation. Individual modules can also be selected:

```bash
./uninstall.sh --modules editors --dry-run
./uninstall.sh --modules editors --apply
```

The module-specific example is an alternative to full uninstallation. See [Uninstallation](UNINSTALLATION.md) for registry behavior, conflict handling and restoration procedures.

## Further documentation

- [Compatibility](COMPATIBILITY.md)
- [Project Scope](SCOPE.md)
- [Package Installation](PACKAGE_INSTALLATION.md)
- [Configuration Transactions](CONFIG_TRANSACTION.md)
- [Installation Registry](INSTALLATION_REGISTRY.md)
- [Historical Adoption](HISTORICAL_ADOPTION.md)
