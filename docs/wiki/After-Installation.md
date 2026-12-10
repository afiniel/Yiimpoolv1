# After installation

1. Reboot the server.
2. Log in again and wait 1–2 minutes for the screens and stratum to start.
3. The login page (MOTD) shows the pool status. Run `motd` to show it again.
4. Check the install: `bash ~/Yiimpoolv1/install/post_install_check.sh`
5. Open your pool:
   - Pool: `https://your-domain/`
   - Admin: `https://your-domain/<your admin url>` (chosen during install)
   - phpMyAdmin: `https://your-domain/phpmyadmin`

## Add your first coin

1. Build the daemon with [DaemonBuilder](DaemonBuilder): `daemonbuilder`.
2. Add the coin in the admin panel (Coins → New) with the same symbol and algorithm.
3. Run `addport` to create its stratum port and start it.

## Where things are

`$STORAGE_ROOT` is `/home/crypto-data` unless you changed it.

| Path | Purpose |
|------|---------|
| `$STORAGE_ROOT/yiimp/site/web` | Web panel |
| `$STORAGE_ROOT/yiimp/site/configuration` | `serverconfig.php` and keys |
| `$STORAGE_ROOT/yiimp/site/stratum` | Stratum binary and `config/*.conf` |
| `$STORAGE_ROOT/yiimp/site/crons` | main, loop2 and blocks crons |
| `$STORAGE_ROOT/yiimp/site/log` | Pool logs (`debug.log`) |
| `$STORAGE_ROOT/wallets` | Coin daemon data directories |
| `$STORAGE_ROOT/daemon_builder` | DaemonBuilder, Berkeley DB and OpenSSL builds |
