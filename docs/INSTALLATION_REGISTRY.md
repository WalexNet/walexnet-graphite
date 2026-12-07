# Installation registry (format 1)

The registry is a read-only index reconstructed from committed deployment
snapshots. It is not a second mutable database. Each new transaction writes
`registry.sequence` and `registry.tsv` before marking the snapshot `completed`.
The deployment lock serializes sequence allocation. A rollback or recovery
never contributes a registry record. A no-op creates neither a snapshot nor a
record. Existing snapshots without a journal are not automatically adopted.

Each journal contains tab-separated module, component, HOME-relative destination,
prior type, prior mode (`-` for absent), installed SHA-256 and installed mode.
The original bytes and permissions are retained in the first recorded snapshot;
subsequent committed journals update the expected installed hash and mode only.
Version information remains in snapshot metadata.conf. Created directories and
Bat cache journals remain in their corresponding snapshots. Do not delete these
snapshots: the registry depends on them.

Run `./scripts/registry-status.sh` for the status of registered files, or
`./scripts/registry-status.sh --index` for the nine-column TSV index:
module, component, destination, original type, original mode, installed hash,
installed mode, first snapshot, last snapshot. Status is managed, modified,
missing or conflict. Identical pre-existing files are not claimed. A manual
restore may change a registered file; status reports drift rather than rewriting
history. Both queries are read-only and refuse concurrent deployments and
unresolved transactions.

This is the foundation for uninstall, not an uninstall implementation. A first
record after upgrading from an older Graphite release may refer to a file already
installed by that release; it is not evidence of the pre-Graphite original.
Adoption of older snapshots, persistent original provenance, uninstall policy,
cache reconciliation and directory ownership across multiple transactions are
separate work. Existing snapshots must be retained. No guarantee of power-loss
durability or protection against unrelated processes editing HOME is provided.
