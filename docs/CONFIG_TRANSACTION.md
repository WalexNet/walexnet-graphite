# Experimental configuration transaction

Run `tests/test-transaction.sh` and `scripts/test-deployment.sh --modules core,terminal,editors,desktop`.
The latter creates and removes an isolated HOME. No package installation or desktop configuration is activated.
The expanded plan adds the two verified vendor files. All targets are captured before writing.
On an ordinary error or handled signal the snapshot is restored. Status is recorded in transaction.status.
Bat builds a disposable cache inside the snapshot, not the user's real cache.
This is not yet a production transaction: empty directories may remain after rollback, concurrent changes are not protected, SIGKILL and power loss require recovery, and publishing/restoring the real Bat cache remains pending. The sandbox runner deletes its state on exit. Do not enable --apply yet.
