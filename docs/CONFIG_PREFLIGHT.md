# Configuration preflight

Run `./scripts/preflight-configs.sh --modules core,terminal,editors,desktop`.
The preflight reuses the existing dry-run deployment checks for candidates only,
then checks planned actions (including vendored checksums). No user files or
state directories are written. Custom XDG config/data roots and ZDOTDIR are
rejected until supported. This is not a transaction, lock, or guarantee against
concurrent filesystem changes. Existing backup allowlist entries are retained
for compatibility with earlier snapshots. Only the exact Bat and XFCE theme
paths are newly authorized. No DMS or Hyprland targets are added.
