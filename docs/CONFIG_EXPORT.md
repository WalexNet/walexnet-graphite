# WalexNET Graphite — Configuration Export

**English** | [Español](es/CONFIG_EXPORT.md)

## Purpose

The configuration exporter collects locally installed application configurations into a compressed archive for development, inspection and configuration synchronization.

It does not deploy configurations, modify repository sources or interact with the installation registry.

## Usage

Display available options:

```bash
./scripts/export-configs.sh --help
```

Preview the export:

```bash
./scripts/export-configs.sh --dry-run
```

Create a configuration archive:

```bash
./scripts/export-configs.sh
```

The archive is created in the user's home directory using the following naming convention:

```text
graphite-configs-YYYYMMDD-HHMMSS-XXXXXX.tar.gz
```

Each export creates a unique archive without overwriting previous exports.

## Manifest-based selection

The exporter uses `configs/manifest.tsv` as its source of configuration mappings.

Only entries marked as `ready` are selected.

The exporter preserves the repository configuration directory structure inside the archive.

Entries marked as `manual` or `experimental` are excluded. Missing local files are reported without interrupting the export.

## Safety mechanisms

The exporter implements the following safeguards:

- Restrictive file permissions and umask.
- Archive permissions set to `600`.
- Relative path validation.
- Rejection of parent directory traversal.
- Rejection of symbolic links in configuration paths below HOME.
- Rejection of unreadable configuration files.
- Temporary workspace cleanup.
- Preservation of original configuration files.
- No modification of repository configuration sources.
- No package installation or elevated privileges.

Unsafe entries abort the export before archive creation.

## Privacy

Files outside the configuration manifest are not automatically exported.

This excludes unmanaged personal configurations, editor histories, backups and DMS configuration files.

However, managed configuration files may themselves contain personal information or machine-specific settings. Archives must be inspected before sharing or incorporating their contents into the repository.

## Limitations

The exporter currently resolves manifest destinations relative to HOME.

Alternative XDG directory locations are not automatically resolved.

The exporter does not include vendored components, installation registry data or configuration transaction snapshots.

An export is not a complete system backup and must not be used as a substitute for the Graphite restoration mechanisms.

The path checks are not designed to protect against malicious concurrent filesystem modifications.

## Testing

Run the dedicated export test suite:

```bash
bash tests/test-export.sh
```

The suite uses an isolated temporary HOME and a simulated repository.

It verifies archive creation, dry-run behavior, file selection, permissions, binary integrity, unmanaged file exclusion, unsafe path rejection, symbolic link rejection and preservation of original configurations.

## Related documentation

- [Configuration Manifest](CONFIG_MANIFEST.md)
- [Local Configuration](LOCAL_CONFIGURATION.md)
- [Configuration Transactions](CONFIG_TRANSACTION.md)
- [Installation Registry](INSTALLATION_REGISTRY.md)
- [Development](DEVELOPMENT.md)
