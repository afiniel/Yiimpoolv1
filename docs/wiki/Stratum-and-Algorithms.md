# Stratum and algorithms

Stratum is compiled from the current [Kudaraidee/yiimp](https://github.com/Kudaraidee/yiimp) source during install and on **Manage and upgrade → Upgrade stratum only**.

## How it is built

- Newest installed GCC 11 or later (current yiimp builds with `-march=x86-64-v2`). On GCC 14+ the legacy C code is built with `-std=gnu17 -fpermissive`.
- randomx is built with CMake first (yiimp's own makefile has no rule for it), then `make -j buildonly`.
- Needs libsodium, libgmp, libcurl, OpenSSL and the MariaDB client headers; the installer adds them.
- The global `gcc` alternative is not changed, so coin builds are unaffected.
- Build output: `/var/log/yiimpool/stratum-build.log`.

## Database migrations

YiiMP ships SQL migrations in `sql/`. YiimPool applies **every** migration newer than the base dump, in date order, and records each one in the `yiimpool_migrations` table. A stratum upgrade applies only new ones, so existing pools pick up new algorithms without re-running old files.

## Algorithms (61)

argon2, argon2d1000, aurum, blake, blake2s, bmw, c11, decred, dmd-gr, drop, equihash, equihash125, equihash144, equihash192, equihash96, **etchash**, **ethash**, **evrprogpow**, **firopow**, flex, fresh, groestl, **homescrypt**, hoohash-pepew, kawpow, keccak, luffa, lyra2, lyra2v2, m7m, meowpow, **meraki**, myr-gr, **nebhash**, neoscrypt, neoscrypt-xaya, nist5, penta, phihash, quark, qubit, **randomscash**, rinhash, scrypt, scryptn, sha256, sib, skein, skein2, soterg, vanilla, velvet, whirlpool, x11, x13, x14, x15, xelisv2-pepew, yescrypt, yespowerADVC, zr5

Bold: added in the yearly update. Enable an algorithm in the admin panel and create a port for it with `addport`.
