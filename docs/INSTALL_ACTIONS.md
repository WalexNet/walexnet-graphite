# Installation actions

**English** | [Español](es/INSTALL_ACTIONS.md)

## Planning and vendored components

The action planner is read-only. It validates the pinned vendor files against `SHA256SUMS` and reports actions for candidate components only. Checksums detect accidental changes, not malicious changes to both the files and checksum list.

The expanded transactional deployment plan includes the verified transient prompt plugin and its original license. Both are handled through the backup and file deployment mechanisms.

## Adaptive Fastfetch logo

`graphite_fetch` selects PNG in local Kitty, text in other interactive terminals (including SSH), and no logo for redirected output. Override the asset directory with `GRAPHITE_FASTFETCH_DIR`. `SHOW_FASTFETCH=true` uses the helper at shell startup for local interactive sessions. The plain `fastfetch` command is not overridden.

## Bat cache

The cache action supports `bat` and `batcat`. Cache rebuilding and publication are integrated into configuration transactions when Bat files change. Cache rollback is handled by the transaction journal. Custom XDG configuration/data paths remain unsupported for deployment. No DMS, Hyprland or Plasma files are changed.

See [Configuration transactions](CONFIG_TRANSACTION.md) and [Uninstallation](UNINSTALLATION.md) for cache handling and limitations.
