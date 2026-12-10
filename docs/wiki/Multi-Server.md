# Multi-server and WireGuard

Choose **WireGuard (multi-server ready)** during install to put the pool on a private WireGuard network. The database server listens on its WireGuard address (`10.0.0.2` by default).

## Add a stratum server

On the main pool: `yiimpool` → **Manage and upgrade** → **Add a new stratum server**. You give the remote server's IP and SSH credentials; YiimPool creates a dedicated database user, connects the server over WireGuard, and installs and starts stratum there (built the same way as on the main server).

The remote server must run a [supported OS](Requirements).
