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
