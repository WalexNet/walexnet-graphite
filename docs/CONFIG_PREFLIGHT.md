# Configuration preflight

**English** | [Español](es/CONFIG_PREFLIGHT.md)

## Usage

```bash
./scripts/preflight-configs.sh --modules core,terminal,editors,desktop
```

Preflight reuses the dry-run deployment checks for candidates only, then checks planned actions (including vendored checksums). No user files or state directories are written.

## Restrictions

Custom XDG config/data roots and `ZDOTDIR` are rejected until supported. Preflight is not a transaction, lock or guarantee against concurrent filesystem changes. Existing backup allowlist entries are retained for compatibility with earlier snapshots. Only the exact Bat and XFCE theme paths were added to that allowlist during manifest integration. No DMS or Hyprland targets are added.

See [Configuration transactions](CONFIG_TRANSACTION.md) for deployment and recovery.
