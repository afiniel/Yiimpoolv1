# Upgrading

## YiimPool installer

`yiimpool` → **Manage and upgrade** → **Upgrade YiimPool installer**. It backs up the system, checks out the newest release tag and verifies services. It never moves to an older release.

## Stratum only

**Manage and upgrade** → **Upgrade stratum only**:

1. Backs up `stratum/config`.
2. Clones the current YiiMP source and rebuilds stratum (see [Stratum and algorithms](Stratum-and-Algorithms)).
3. Restores your configs and re-applies pool credentials to every `*.conf`.
4. Applies new database migrations on the database server, which adds new algorithms.

## Restore

**Manage and upgrade** → **Restore from backup** restores a backup made by the upgrade (`~/yiimpool_backups`).
