# Installation registry (format 1)

**English** | [Español](es/INSTALLATION_REGISTRY.md)

## Architecture

The registry is a read-only index reconstructed from committed deployment snapshots. It is not a second mutable database. Each new transaction writes `registry.sequence` and `registry.tsv` before marking the snapshot `completed`. The deployment lock serializes sequence allocation. A rollback or recovery never contributes a registry record. A no-op creates neither a snapshot nor a record. Existing snapshots without a journal are not automatically adopted.

Each deployment journal contains tab-separated module, component, HOME-relative destination, prior type, prior mode (`-` for absent), installed SHA-256 and installed mode. The original bytes and permissions are retained in the first recorded snapshot; subsequent committed deployment journals update the expected installed hash and mode only. Version information remains in snapshot `metadata.conf`. Created directories and Bat cache journals remain in their corresponding snapshots. Do not delete these snapshots: the registry depends on them.

## Status and index

```bash
./scripts/registry-status.sh
./scripts/registry-status.sh --index
```

The second command prints the nine-column TSV index: module, component, destination, original type, original mode, installed hash, installed mode, first snapshot, last snapshot. Status is `managed`, `modified`, `missing` or `conflict`. Identical pre-existing files are not claimed. A manual change to a registered file is reported as drift rather than rewriting history. Both queries are read-only and refuse concurrent deployments and unresolved transactions.

## Lifecycle and provenance

The registry supports transactional uninstallation and undo. A `removed` record is replayed only for a completed uninstall transaction and must match an active prior record and the captured file. Subsequent installs start a new ownership lifetime. Undo of the latest completed uninstall commits a new normal registry entry; see [Uninstallation](UNINSTALLATION.md).

A first record after upgrading from an older Graphite release may refer to a file already installed by that release; it is not evidence of the pre-Graphite original. Explicit historical adoption uses eligible older snapshots and excludes paths ever registered, including removed paths. See [Historical adoption](HISTORICAL_ADOPTION.md).

Generic restore apply is blocked when any committed registry journal exists. Existing snapshots must be retained. No guarantee of power-loss durability or protection against unrelated processes editing HOME is provided. Uninstallation does not remove directories or packages.
