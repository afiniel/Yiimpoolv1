# Troubleshooting

| Symptom | What to check |
|---------|---------------|
| Install stops at "Stratum build failed" | `/var/log/yiimpool/stratum-build.log`. Re-run **Upgrade stratum only** after fixing. |
| "Unsupported operating system" | Use a [supported release](Requirements). |
| `php8.1 is not available from packages.sury.org` | The server cannot reach packages.sury.org, or the release is not supported there yet. |
| 502 Bad Gateway | `systemctl status php8.1-fpm`. `/etc/nginx/yiimpool/php_fastcgi.conf` must point at the same PHP version. |
| HTTP 500 on the pool page | `$STORAGE_ROOT/yiimp/site/log/` and `/var/log/nginx/error.log`; check `serverconfig.php` database settings. |
| A screen shows red in the MOTD | `screens restart main` (or loop2, blocks, debug). |
| Stratum "not running" in the MOTD | Start the coin's port: `stratum.<coin> start <coin>`. |
| DaemonBuilder cannot find Berkeley DB | Re-run the DaemonBuilder setup; libraries belong in `$STORAGE_ROOT/daemon_builder/berkeley`. |
| "Could not find directory containing wallet files" | The archive has no daemon binary for Linux x86_64. |
| Packages skipped with a warning | Optional packages your release no longer ships; the install continues. |

Still stuck? Open an [issue](https://github.com/afiniel/Yiimpoolv1/issues) with your OS, YiimPool version (`cat /etc/yiimpoolversion.conf`) and the relevant log.
