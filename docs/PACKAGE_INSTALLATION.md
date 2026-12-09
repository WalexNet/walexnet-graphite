# WalexNET Graphite — Explicit package installation

**English** | [Español](es/PACKAGE_INSTALLATION.md) · [README](../README.md)

Graphite separates package management from user configuration deployment. Run all commands as a regular user from the repository root.

## Planning, installation and deployment

Preview missing required packages, or include optional packages in the plan:

```sh
./install.sh --modules core,terminal,editors --package-plan
./install.sh --modules core,terminal,editors --package-plan --with-optional
```

Choose one installation variant after reviewing the corresponding plan:

```sh
./install.sh --modules core,terminal,editors --install-packages
./install.sh --modules core,terminal,editors --install-packages --with-optional
```

Once dependencies are installed, preview and apply configuration deployment separately:

```sh
./install.sh --modules core,terminal,editors --dry-run
./install.sh --modules core,terminal,editors --apply
```

## Package selection and privileges

The default package selection includes missing required packages only. With `--with-optional`, available optional packages are included; unavailable optional packages are skipped. Unavailable required packages stop the operation. Already installed packages are not explicitly requested again. No sudo is invoked if nothing is missing.

Both modes use local package databases to determine package selection; no implicit refresh is performed during preview. Package installation requires interactive consent and invokes sudo only for the package manager. Do not run Graphite as root.

## Package manager behavior

APT uses `apt-get --simulate install --no-install-recommends --no-remove` for preview and the corresponding real install command.

Pacman previews against existing local sync databases and uses `pacman -Syu --needed` for actual installation to avoid partial upgrades. This may upgrade the entire system; the preview is not an exact full-upgrade simulation.

The package manager retains its own confirmation prompts. Graphite does not automatically remove packages, add repositories, invoke AUR helpers, or change system service settings directly. Package maintainer scripts may nevertheless change services and system files.

## Configuration transaction boundaries

Package changes are not covered by configuration snapshots or rollback. The package-only modes never deploy user configurations; run a fresh dry-run after installation and apply separately.

Optional package selection is intentionally not accepted with `--apply` or `--sandbox`. The package manager owns its own locking; Graphite configuration locks do not cover external package operations.

## Further documentation

- [Installation](INSTALLATION.md)
- [Compatibility](COMPATIBILITY.md)
- [Configuration Transactions](CONFIG_TRANSACTION.md)
- [Project Scope](SCOPE.md)
