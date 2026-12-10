# For contributors

## Layout

| Folder | Purpose |
|--------|---------|
| `install/` | Entry point, pre-flight, user setup, menus, shared `functions.sh` (copied to `/etc/functions.sh`) |
| `yiimp_single/` | Single-server and remote-stratum install steps, NGINX confs, MOTD |
| `yiimp_upgrade/` | Upgrades, health check, database tools |
| `daemon_builder/` | DaemonBuilder and its dependencies |
| `tests/` | CI checks run on every supported OS |
| `docs/wiki/` | This wiki (published by the `Wiki` workflow) |

Upstream YiiMP changes are ported into this layout, never by copying upstream's own structure.

## Shared helpers (`install/functions.sh`)

`detect_distro`, `is_ubuntu`, `is_debian`, `apt_install_available`, `add_php_repository`, `mariadb_repo_line`, `build_stratum`, `apply_yiimp_migrations`, `build_bdb`, `fetch_verified`, `legacy_cflags`, `install_stage`, `yiimpool_ui_init`.

## Checks

- `git ls-files '*.sh' | xargs shellcheck -S error`
- `tests/build_stratum_test.sh` and `tests/build_bdb_test.sh` (run in CI on Ubuntu 22.04/24.04/26.04 and Debian 12/13)

Update the README, this wiki and `CHANGELOG.md` with every change.
