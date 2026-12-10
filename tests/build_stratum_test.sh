#!/usr/bin/env bash
# CI check: on the current OS, install stratum build deps, compile the
# latest yiimp stratum with the installer's own helpers and apply every
# yiimp SQL migration to a scratch MariaDB database.
# Usage: tests/build_stratum_test.sh [yiimp repo url]
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
YIIMP_REPO="${1:-https://github.com/Kudaraidee/yiimp.git}"
WORK="$(mktemp -d)"
export STRATUM_BUILD_LOG="$WORK/stratum-build.log"

# shellcheck source=../install/functions.sh
source "$REPO_DIR/install/functions.sh"

detect_distro || { echo "Unsupported OS for YiimPool"; exit 1; }
echo "OS: ${DISTRO_NAME} (DISTRO=${DISTRO}, codename=$(distro_codename))"

sudo apt-get update -qq
install_stratum_build_deps

git clone --depth 1 "$YIIMP_REPO" "$WORK/yiimp"
build_stratum "$WORK/yiimp/stratum" || { cat "$STRATUM_BUILD_LOG"; exit 1; }
usage=$("$WORK/yiimp/stratum/stratum" 2>&1 || true)
echo "$usage" | grep -q usage

echo "--- database migrations"
hide_output sudo apt-get install -y mariadb-server
(sudo service mariadb start || sudo service mysql start) >/dev/null 2>&1 || true
sleep 3
sudo mariadb -e "ALTER USER 'root'@'localhost' IDENTIFIED VIA mysql_native_password USING PASSWORD('ci') OR unix_socket; CREATE DATABASE IF NOT EXISTS yiimpci"
zcat "$WORK/yiimp/sql/"*complete_export.sql.gz | sudo mariadb yiimpci
apply_yiimp_migrations "$WORK/yiimp/sql" yiimpci ci fresh
algos=$(sudo mariadb -N yiimpci -e "SELECT COUNT(*) FROM algos")
files=$(ls "$WORK/yiimp/sql/"*.sql | wc -l)
tracked=$(sudo mariadb -N yiimpci -e "SELECT COUNT(*) FROM yiimpool_migrations")
echo "algos=${algos} sql_files=${files} tracked=${tracked}"
[ "$tracked" -eq "$files" ]
echo "OK"
