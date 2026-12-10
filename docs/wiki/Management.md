# Management menu and commands

## `yiimpool`

Opens the main menu from anywhere:

| Item | What it does |
|------|--------------|
| Install / Reinstall YiiMP pool | Runs the pool installer |
| Manage and upgrade | Upgrades, stratum servers, backups, health check, database tools |
| DaemonBuilder | Opens `daemonbuilder` |
| System health check | Disk, memory, swap, load, services, stratum sessions, DB sizes, SSL expiry |

The menu also tells you when a newer YiimPool release is out.

**Manage and upgrade:** upgrade the installer, upgrade stratum only (rebuild plus new algorithms), add a stratum server, restore from backup, health check, update history, database tools.

## Everyday commands

| Command | Purpose |
|---------|---------|
| `motd` | Pool and system status |
| `screens start\|stop\|restart main\|loop2\|blocks\|debug` | Control the pool screens |
| `screen -r main` | Attach to a screen; detach with Ctrl+A then D |
| `daemonbuilder` | Build or update coin daemons |
| `addport` | Add a stratum port for a coin |
| `stratum.<coin> start\|stop <coin>` | Control one coin's stratum |

## The MOTD

Shown at login on Ubuntu and Debian. It shows uptime, load, memory and disk bars, the state of nginx, PHP-FPM, memcached and MariaDB, how many stratum ports are running, the four pool screens, pending updates and whether a reboot is needed.
