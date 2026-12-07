# Uninstallation planning

`./uninstall.sh --dry-run` (default) and `--status` list registered files and proposed actions. Use `--modules editors` or a comma-separated selection to narrow the plan. No files or snapshots are changed. `--apply` is deliberately rejected.

Actions: `restore` (first known original), `remove` (originally absent), `keep-modified`, `keep-missing`, `keep-conflict`, `keep-invalid-original`, `defer-bat-cache`. The exact current ready manifest plus the two vendor files limits eligible paths. Unregistered files are not included. The current content hash, mode and owner must match the registry expectations. Backup ancestry and original mode are checked; historical original bytes do not have a recorded hash. Bat is deferred until its cache can be reconciled. A shared lock prevents concurrent Graphite writes during planning.

Public apply remains disabled pending manual restoration and cache reconciliation. No package removal or directory cleanup is implemented.

## Sandbox execution and registry removal

`tests/test-uninstall.sh` now exercises the internal `uninstall_run` function in a temporary HOME. The public CLI remains read-only (`--apply` still rejected). The function requires a regular user and an isolated `/tmp` HOME and state, takes the deployment lock, checks pending transactions, captures all eligible files, and writes a new journal. A `removed` record is replayed only for a completed uninstall transaction; it must match an active prior record and the captured file. Subsequent installs start a new ownership lifetime. Historical adoption excludes paths ever registered, including removed paths.

Only `restore` and `remove` entries are executed. Bat is still deferred, and directories and packages are retained. The uninstall journal stores pre-uninstall files for rollback and interruption recovery using the existing recovery script. Ordinary `restore.sh` rejects uninstall journals until registry-aware undo is implemented. No power-loss durability or protection against unrelated processes modifying files concurrently is claimed. Manual restoration of older installation snapshots still requires registry reconciliation. No real HOME uninstall is enabled yet.

## Bat cache reconciliation (sandbox only)

The internal `uninstall_run core 1` opt-in rebuilds Bat's cache from the remaining
configuration directory, with `BAT_CONFIG_PATH=/dev/null` to avoid loading a
possibly stale theme selection. It stages the build in the uninstall snapshot,
checks that Bat can list themes, journals replaced cache files before publishing,
verifies the published bytes and checks theme listing again. A build or publish
failure rolls back both configuration and cache. Other cache files are left
untouched. If any registered Bat file is not eligible, all otherwise eligible
Bat files are deferred as a group. The public plan still defers Bat and public
apply remains disabled. The new automated test uses a mock Bat executable;
actual Bat compatibility must be validated separately. No historical cache is
adopted or restored as the baseline. The staged cache is retained in the snapshot.

### Undo a completed uninstall (experimental)

`./scripts/undo-uninstall.sh --snapshot ID --dry-run` previews the latest committed
registry journal if it is an uninstall. No public apply is available. The internal
`undo_uninstall_run` is sandbox-only. All destinations must still match the
post-uninstall baseline (original bytes/mode or absence), and the uninstall
backup must match the prior installed SHA-256 and mode. A conflict rejects the
entire operation. The undo takes a new snapshot of this baseline, reinstates the
saved Graphite bytes, and commits a new normal registry entry. The original
baseline is therefore equivalent in bytes and mode, but its snapshot ID changes.
Bat cache is rebuilt from current themes, including subsequent additions, with
rollback on failure. Historic snapshots are retained. The generic restore script
refuses uninstall and undo journals; generic restoration of older installation
snapshots is not yet registry-aware. Concurrent external writes and power loss
are not covered by the advisory lock or atomic status marker.
