#!/usr/bin/env bash
# CI check: build Berkeley DB 4.8 (the oldest one DaemonBuilder offers) with
# the installer's helpers and flags on the current OS.
set -euo pipefail
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=../install/functions.sh
source "$REPO_DIR/install/functions.sh"

detect_distro || { echo "Unsupported OS for YiimPool"; exit 1; }
sudo apt-get update -qq
hide_output sudo apt-get install -y build-essential curl ca-certificates

DB_PREFIX="$(mktemp -d)"
BUILD_TMP="$(mktemp -d)"
LEGACY_CFLAGS="-O2 $(legacy_cflags)"
build_bdb 4.8 https://download.oracle.com/berkeley-db/db-4.8.30.NC.tar.gz \
    12edc0df75bf9abd7f82f821795bcee50f42cb2e5f76a6a281b85732798364ef db4
test -f "$DB_PREFIX/berkeley/db4/lib/libdb_cxx-4.8.a"
test -f "$DB_PREFIX/berkeley/db4/include/db_cxx.h"
echo "OK"
