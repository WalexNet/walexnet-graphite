# Uninstallation planning

`./uninstall.sh --dry-run` (default) and `--status` list registered files and proposed actions. Use `--modules editors` or a comma-separated selection to narrow the plan. No files or snapshots are changed. `--apply` is deliberately rejected.

Actions: `restore` (first known original), `remove` (originally absent), `keep-modified`, `keep-missing`, `keep-conflict`, `keep-invalid-original`, `defer-bat-cache`. The exact current ready manifest plus the two vendor files limits eligible paths. Unregistered files are not included. The current content hash, mode and owner must match the registry expectations. Backup ancestry and original mode are checked; historical original bytes do not have a recorded hash. Bat is deferred until its cache can be reconciled. A shared lock prevents concurrent Graphite writes during planning.

Future apply must revalidate under an exclusive lock, capture the pre-uninstall files, journal registry removals at the transaction commit point, prevent historical re-adoption, and reconcile manual restoration and cache. No package removal, directory cleanup, or configuration writes are implemented here.
