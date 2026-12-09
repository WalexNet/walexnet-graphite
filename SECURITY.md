# Security policy

**English** | [Español](SECURITY.es.md)

## Supported versions

Graphite 2.0.0-dev is under development. No stable 2.x release or maintenance period is promised yet. The historical 1.0.0 release is not actively maintained. This policy must be reviewed before publishing 2.0.0.

## Reporting a vulnerability

Contact the maintainer privately at walter@walex.net. Reports in English or Spanish are welcome. Do not publish an exploitable vulnerability, credentials, personal configuration or unredacted logs in a public issue. Provide the affected version or commit, distribution and version, reproduction steps using an isolated HOME, expected and actual behavior, and relevant redacted evidence. Do not send private keys, complete HOME archives or backup snapshots.

The maintainer will review reports and coordinate fixes and disclosure as resources permit; no response deadline is guaranteed.

## Security boundaries

Run Graphite as a regular user. Elevated privileges are limited to explicitly requested package-manager operations. Review plans before applying changes; keep snapshots private and retain them. Configuration rollback does not undo package changes. Graphite uses validated paths, backups, journals and advisory locks; these do not protect against hostile concurrent filesystem changes, arbitrary untrusted executables or power-loss durability failures. The temporary HOME test environment is not an OS security sandbox. Vendor checksums detect accidental changes but are not independent authenticity proofs. Inspect exports before sharing.

See [project scope](docs/SCOPE.md), [configuration transactions](docs/CONFIG_TRANSACTION.md), [package installation](docs/PACKAGE_INSTALLATION.md) and [contributing](CONTRIBUTING.md).
