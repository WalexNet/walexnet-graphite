# Configuration transactions

**English** | [Español](es/CONFIG_TRANSACTION.md)

## Execution modes

```bash
./install.sh --modules editors --dry-run
./install.sh --modules editors --sandbox
./install.sh --modules editors --apply
```

Dry-run prints the plan and validates the real HOME without creating state. Sandbox audits package availability and deploys configurations for installed applications into a temporary HOME. A successful sandbox removes its state; a failed sandbox is retained and its path printed for diagnosis.

Apply requires a regular user and interactive confirmation. Missing required packages stop apply; missing optional applications are skipped. Apply does not install packages or change system settings. Package installation is a separate explicit mode; `--with-optional` is not accepted with `--apply` or `--sandbox`. Do not combine execution modes.

## Snapshots, locking and rollback

The expanded plan adds the two verified vendor files. All targets are captured before writing. On an ordinary error or handled signal the snapshot is restored. Status is recorded in `transaction.status`.

New snapshots record HOME. Existing backup roots must be owned by the user with mode `0700` and no symbolic-link ancestors. A nonblocking advisory `flock` on the backup root coordinates Graphite deployments and explicit restores using the same state directory. Unresolved transaction states block new deployments.

Unchanged configurations do not create snapshots or repair missing Bat caches. Rollback removes only recorded, previously absent, empty directories.

## Bat cache publication

When Bat files change, the transaction builds the cache in a staging directory and checks for `walexnet-graphite` in `--list-themes`. Generated top-level regular files are published individually under `${XDG_CACHE_HOME:-$HOME/.cache}/bat` after recording their previous contents or absence in `bat-journal`. Unrelated cache files are retained.

The journal binds recovery to the same cache path; custom `BAT_CACHE_PATH` values and symlinked cache paths are rejected. Published files are compared byte-for-byte with staged files and the theme is checked using the published cache path before marking completion. A failed check triggers rollback.

Publication is not atomic across the whole cache set and does not coordinate with other Bat processes. Cache directories can remain empty after rollback. The staging directory and previous replaced cache files are retained in the snapshot.

## Recovery and restoration

```bash
./scripts/recover-transaction.sh --snapshot ID --dry-run
./scripts/recover-transaction.sh --snapshot ID --apply
```

Review the plan before applying recovery. Recovery is scoped to snapshots bound to the current HOME. Preparing transactions are marked aborted without restoring partial captures; deploying and rollback-failed states can restore captured files. Explicit recovery may overwrite existing user changes.

```bash
./scripts/restore.sh --list
./scripts/restore.sh --snapshot ID --dry-run
```

Generic restore is blocked for apply when any committed registry journal exists, even if its active index is empty. Legacy backups without HOME metadata can still be eligible for ordinary restore, subject to current restrictions. Where a full snapshot restore is permitted, recorded cache files are also restored; partial restores of snapshots with a cache journal are rejected. Existing snapshots without a cache journal remain supported subject to the same restrictions.

Use the registry-aware uninstall and undo interfaces for completed installations and uninstalls. See [Uninstallation](UNINSTALLATION.md).

## Tests and limitations

```bash
bash tests/test-transaction.sh
./scripts/test-deployment.sh --modules core,terminal,editors,desktop
```

The deployment test uses an isolated HOME and does not install packages or activate desktop configuration. Transaction tests include mocked Bat behavior; this is not proof of compatibility with every real Bat version.

Do not run editors or Bat cache rebuilds concurrently with deployment or restore. Locks are advisory and coordinate only clients sharing the same state directory. They do not prevent unrelated programs from changing files. `SIGKILL` is not caught; atomic status renames do not guarantee durability after power loss. Empty directories may remain after rollback. Retain snapshots and use recovery for unfinished transactions.
