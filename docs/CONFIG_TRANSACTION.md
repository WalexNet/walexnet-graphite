# Experimental configuration transaction

Run `tests/test-transaction.sh` and `scripts/test-deployment.sh --modules core,terminal,editors,desktop`.
The latter creates and removes an isolated HOME. No package installation or desktop configuration is activated.
The expanded plan adds the two verified vendor files. All targets are captured before writing.
On an ordinary error or handled signal the snapshot is restored. Status is recorded in transaction.status.
Bat builds a disposable cache inside the snapshot, not the user's real cache.
This is not yet a production transaction: empty directories may remain after rollback, concurrent changes are not protected, SIGKILL and power loss require recovery, and publishing/restoring the real Bat cache remains pending. The sandbox runner deletes its state on success. Do not enable --apply yet.

## Hardened sandbox and recovery

The installer now accepts `--sandbox` with the existing profile/module options.
It audits package availability, then deploys only configurations for installed
applications into a temporary HOME. `--dry-run` also prints the configuration
plan and validates the real HOME without creating state. `--apply` is still
blocked: real Bat cache publication and rollback are not implemented.

New snapshots record HOME, and existing backup roots must be owned by the user
with mode 0700 and no symbolic-link ancestors. A nonblocking advisory `flock`
on the backup root coordinates Graphite deployments and explicit restores using
the same state directory. Unresolved transaction states block new deployments.
Snapshots are not created for unchanged files; this does not repair missing Bat
caches. Rollback removes only recorded, previously absent, empty directories.
A failed sandbox is retained and its path printed for diagnosis.

For interrupted transactions use `scripts/recover-transaction.sh --snapshot ID
--dry-run`, then `--apply` only after reviewing the plan. Recovery is scoped to
snapshots bound to the current HOME. Preparing transactions are marked aborted
without restoring partial captures; deploying and rollback-failed states can
restore the captured files. Existing user changes may be overwritten by explicit
recovery. Legacy backups without HOME metadata still support ordinary restore.
A lock is advisory, does not prevent other programs modifying the filesystem,
and coordinates only clients using the same state directory. Atomic status
renames do not guarantee durability after power loss; SIGKILL is not caught.

## Bat cache publication (sandbox)

The transaction builds Bat's cache in a staging directory and checks for
`walexnet-graphite` in `--list-themes`. Generated top-level regular files are
published individually under `${XDG_CACHE_HOME:-$HOME/.cache}/bat` after
recording their previous contents or absence in `bat-journal`. Unrelated
cache files are retained. The journal binds recovery to the same cache path;
custom BAT_CACHE_PATH values and symlinked cache paths are rejected. A full
snapshot restore also restores the recorded cache files; partial restores of
snapshots with a cache journal are rejected. Existing snapshots without a
journal remain supported.

Publication is not atomic across the whole cache set and does not coordinate
with other Bat processes. Cache directories can remain empty after rollback.
The staging directory and previous replaced cache files are retained in the
snapshot. Tests use a mock Bat; real Bat publication remains to be validated
in a sandbox. `--apply` and `--with-optional` remain disabled. No packages
are installed by this update.

## Configuration-only apply

`./install.sh --modules editors --apply` requires a regular user and an
interactive confirmation. It does not invoke package installation or change
system settings. Missing required packages stop apply; missing optional
applications are skipped. The package plan remains informational. Use
`--sandbox` first. Do not combine execution modes. Package installation and
`--with-optional` are not implemented yet.

When Bat files change, the cache journal is prepared before publication.
Published files are compared byte-for-byte with staged files and the theme is
checked using the published cache path before marking completion. A failed
check triggers rollback. Identical configurations do not repair a separately
removed cache. Cache files are not published as one atomic group.

Use `scripts/restore.sh --list` and `scripts/restore.sh --snapshot <ID>
--dry-run` before restoring. Restore can overwrite later changes. Do not run
other editors or Bat cache rebuilds concurrently with deployment or restore.
