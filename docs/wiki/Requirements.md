# Requirements and supported OS

## Operating systems

| Release | Status |
|---------|--------|
| Ubuntu 26.04 LTS (Resolute) | Supported |
| Ubuntu 24.04 LTS (Noble) | Supported |
| Ubuntu 22.04 LTS (Jammy) | Supported |
| Debian 13 (Trixie) | Supported |
| Debian 12 (Bookworm) | Supported |

Other releases are refused at the pre-flight check. End-of-life releases (Ubuntu 25.04, 23.04, 20.04 and older, Debian 11 and older) no longer get MariaDB, PHP or NGINX repository builds, so an install there fails partway. Every supported release is built by CI on each change: the stratum compile, the full YiiMP database migration and a Berkeley DB build.

Only x86_64 is supported. Raspberry Pi OS is not.

## Server

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| RAM | 4 GB | 8 GB+ |
| CPU | 2 cores | 4+ cores |
| Disk | 20 GB | 40 GB+ |
| Network | Static IP | Static IP + domain |

Use a **fresh** server. Point your domain or subdomain at the server's IP before you start if you want a Let's Encrypt certificate. Servers with less than 1.5 GB RAM get a 3 GB swap file automatically.
