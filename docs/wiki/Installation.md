# Installation

Log in as a user with `sudo` (or root on a fresh VPS) and run:

```bash
curl https://raw.githubusercontent.com/afiniel/Yiimpoolv1/master/install.sh | bash
```

The script installs git, clones the installer at the current release tag into `~/Yiimpoolv1` and opens the setup wizard. To install a specific release: `curl ... | TAG=v2.7.6 bash`.

## What the wizard asks

1. **User** — create a new sudo user for the pool, or use the current one. You can switch SSH to key-only login here.
2. **Server layout** — single server, or WireGuard (multi-server ready).
3. **Domain** — root domain or subdomain, and whether to use Let's Encrypt or a self-signed certificate.
4. **Admin panel** — username, password and the admin URL.
5. **Support email and other pool settings.**

Database, stratum and blocknotify passwords are generated for you.

## What it does

The install shows **Step n of N** with elapsed time. The steps are:

| Step | What happens |
|------|--------------|
| System packages | MariaDB 11.8 repo, PHP 8.1 from packages.sury.org, NGINX mainline, Certbot |
| SSL | Self-signed certificate (Let's Encrypt later if a domain is set) |
| Database | Creates the YiiMP database and users, imports the base dump and **every** YiiMP migration |
| NGINX and PHP-FPM | Pool, admin and phpMyAdmin sites |
| Web | YiiMP web app, `serverconfig.php`, crons |
| Stratum | Compiles stratum from current YiiMP (several minutes) |
| Coin build tools | Berkeley DB 4.8–18, OpenSSL 1.0.2 and DaemonBuilder |
| Cleanup | Screens, autostart, MOTD, firewall and SSH hardening |

The full install log is in `~/crypto-data/yiimp/yiimp_setup/log/installer.log` (under your storage root) and the stratum build log in `/var/log/yiimpool/stratum-build.log`.

When it finishes, **reboot** and continue with [After installation](After-Installation).
