# Uninstallation and restoration

**English** | [Español](es/UNINSTALLATION.md)

## Current public interface

Inspect the registry and preview the proposed actions before applying changes:

```bash
./uninstall.sh --status
./uninstall.sh --dry-run
```

Planning is the default. Neither command changes files or snapshots. A shared lock prevents concurrent Graphite writes during planning.

To narrow the selection, use a module or a comma-separated list. Start with a selective test:

```bash
./uninstall.sh --modules editors --dry-run
./uninstall.sh --modules editors --apply
```

To uninstall the full registered selection:

```bash
./uninstall.sh --apply
```

Public apply requires a non-root user, interactive stdin and stdout, the standard HOME-relative configuration layout, no sandbox marker and explicit confirmation under the exclusive lock. Any protected entry in the selected modules rejects the entire public uninstall. Choose a smaller selection or resolve the conflict manually. The preview is not a guarantee of success. The plan is rechecked after confirmation, and each file's installed hash and mode are checked immediately before applying it.

## Additional full-installation resources

After the configuration transaction, public uninstall separately offers to remove recorded compatibility links (core), restore the original login shell (terminal) and remove a recorded, unchanged Graphite font bundle (desktop). It retains preexisting resources. These steps have independent checks and confirmations. Declining or failing a later step does not undo the configuration uninstall; subsequent runs can address remaining resources. Packages remain installed. Undo-uninstall restores configurations only, not these separate resources. Log out and back in after restoring the login shell.

## Eligibility and actions

Only the exact current ready manifest destinations and the two vendor files are eligible. Unregistered files are not included. Current content hash, mode and owner must match the registry expectations. Backup ancestry and original mode are checked; historical original bytes do not have a recorded hash.

Planning actions include:

- `restore`: restore the first known original.
- `remove`: remove a file that was originally absent.
- `keep-modified`, `keep-missing`, `keep-conflict`, `keep-invalid-original`: protect files with changes, missing content, conflicts or invalid originals.
- `defer-bat-cache`: defer Bat files when cache reconciliation cannot proceed.

Only restore and remove actions are executed in the configuration transaction. Packages and configuration directories are retained. The uninstall journal captures pre-uninstall files for rollback and interruption recovery. A `removed` record is replayed only for a completed uninstall transaction; it must match an active prior record and the captured file. Subsequent installs start a new ownership lifetime. Historical adoption excludes paths ever registered, including removed paths.

## Bat cache reconciliation

The public plan includes Bat. Preflight checks the executable and cache location before confirmation. If any registered Bat file is ineligible, all otherwise eligible Bat files are deferred as a group.

The cache is rebuilt from the remaining configuration directory with `BAT_CONFIG_PATH=/dev/null`, avoiding a possibly stale theme selection. The build is staged in the uninstall snapshot, theme listing is checked, replaced cache files are journaled before publishing, and published bytes and theme listing are verified. Build or publication failures roll back configuration and cache. Other cache files are left untouched. No historical cache is adopted or restored as the baseline. The staged cache is retained in the snapshot.

## Undo a completed uninstall

Use the uninstall completion ID printed by Graphite in place of `ID`:

```bash
./scripts/undo-uninstall.sh --snapshot ID --dry-run
./scripts/undo-uninstall.sh --snapshot ID --apply
```

Only the latest completed uninstall registry journal can be undone, with the same interactive safeguards. Do not install or adopt anything between uninstall and undo. Close applications that may write their configuration during the operation.

All destinations must still match the post-uninstall baseline (original bytes and mode, or absence), and the uninstall backup must match the prior installed SHA-256 and mode. A conflict rejects the entire operation. Undo takes a new snapshot of this baseline, reinstates the saved Graphite bytes and commits a new normal registry entry. The original baseline is equivalent in bytes and mode, but its snapshot ID changes. Bat cache is rebuilt from current themes, including subsequent additions, with rollback on failure.

## Recovery and limitations

Keep all snapshots. Generic `restore.sh --apply` is blocked if any committed registry journal exists, including when its active index is empty: legacy restores cannot yet reconcile registry history. Generic restoration also refuses uninstall and undo journals. Recovery of unfinished transactions remains separate and uses the existing recovery script.

Neither uninstall nor undo removes packages or configuration directories. Separate font removal can remove the managed font bundle directory. Power-loss durability, third-party concurrent writes and cryptographic proof of historical originals remain outside the guarantees. The advisory lock only coordinates Graphite operations.

## Testing

`tests/test-uninstall.sh` exercises the internal `uninstall_run` function in a temporary HOME. `tests/test-uninstall-cli.sh` uses actual Vim configuration in a temporary HOME and a pseudoterminal (`script` from util-linux) to test public apply and undo, noninteractive refusal, cancellation and rejection of modified files. It skips if Vim or script is unavailable. The test is environment-isolated, not an OS security sandbox. Other suites cover mocked Bat failures and internal real-configuration integration. Actual Bat compatibility must be validated separately from mocked tests.

## Historical development note

Earlier revisions limited `uninstall_run` and `undo_uninstall_run` to an isolated `/tmp` HOME and state, rejected public apply, and initially deferred Bat. The internal `uninstall_run core 1` opt-in introduced Bat reconciliation. These restrictions describe earlier development stages, not the current public interface documented above.

## Related documentation

- [Installation](INSTALLATION.md)
- [Installation registry](INSTALLATION_REGISTRY.md)
- [Configuration transactions](CONFIG_TRANSACTION.md)
- [Historical adoption](HISTORICAL_ADOPTION.md)
