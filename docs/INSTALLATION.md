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
