# Historical adoption

**English** | [Español](es/HISTORICAL_ADOPTION.md)

Run `scripts/adopt-installation.sh --dry-run` first. `--apply` requires confirmation and only writes state. Both modes lock the backup directory (shared for dry-run, exclusive for apply). No configuration or cache is changed.

Only ready manifest destinations and the two vendor files are eligible. The current content and permissions must match the repository. Existing registered paths, paths without a historical completed snapshot, links and ambiguous first timestamps are excluded. Originals are copied from the earliest known completed legacy snapshot into a new adoption journal, with source IDs in `adoption.sources.tsv`. The old snapshots are unchanged. The ordinary restore command refuses adoption journals; they are origins for subsequent uninstallation, not backups of the immediately previous state. If interrupted during preparation, use the existing recovery command to mark the journal aborted.

Legacy manifests do not prove which content was installed or that the first known snapshot predates all Graphite usage. Adoption requires user approval. Timestamp ordering assumes the system clock did not move backwards; equal first timestamps for a destination are excluded. Keep the historical snapshots. Historical cache adoption is not implemented. The current public uninstaller is documented in [Uninstallation](UNINSTALLATION.md); adoption records provide origins for later uninstall operations, not backups of the immediately previous state. Existing registered paths are not retroactively reconciled. The current implementation does not guard against non-Graphite processes modifying files concurrently.
