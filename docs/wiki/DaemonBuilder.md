# DaemonBuilder

`daemonbuilder` compiles coin daemons for your pool, or installs precompiled wallet archives.

## Building a coin

1. Run `daemonbuilder` → **Build a new coin daemon**.
2. Choose how to build: autogen/configure with a bundled Berkeley DB (4.8, 5.1, 5.3, 6.2), `makefile.unix`, CMake, or a precompiled archive (`.zip`, `.tar.gz`, `.tgz`, `.7z`).
3. Give the coin's git URL (and branch) or the archive URL.
4. The daemon is installed, a data directory is created under `$STORAGE_ROOT/wallets/.<coin>`, and it is set to start on reboot.

Then run `addport` to create the coin's stratum port.

## Bundled libraries

Older coins need old Berkeley DB or OpenSSL versions. They are built once during install, from HTTPS sources with SHA-256 checks:

| Library | Location |
|---------|----------|
| Berkeley DB 4.8 / 5.1 / 5.3 / 6.2 / 18.1 | `$STORAGE_ROOT/daemon_builder/berkeley/{db4,db5,db5.3,db6.2,db18}` |
| OpenSSL 1.0.2g | `$STORAGE_ROOT/daemon_builder/openssl` |

Pools installed before the yearly update had these in `$STORAGE_ROOT/berkeley` and `$STORAGE_ROOT/openssl`, where coin builds could not find them; re-running the DaemonBuilder setup links them into place.

## Precompiled archives

Archives often lose the executable bit (zip especially). DaemonBuilder now marks every ELF binary in the archive executable before it looks for `*d`, `*-cli`, `*-tx` and `*-wallet` files, so "could not find directory containing wallet files" no longer happens for those archives.

## Compilers

Coins are built with the system compiler. On Debian 13 and Ubuntu 26.04 (GCC 14 and 15) very old C code may need `-std=gnu17 -fpermissive`; the bundled Berkeley DB builds use these flags automatically.
