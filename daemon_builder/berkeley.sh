#!/usr/bin/env bash

#####################################################
# Created by Afiniel for Yiimpool use
#
# This script builds and installs various versions of
# Berkeley DB and related components required for
# cryptocurrency daemon compilation. It includes
# BDB 4.8, 5.1, 5.3, 6.2, 18, OpenSSL, and
# bls-signatures.
#
# Author: Afiniel
# Date: 2024-07-15
#####################################################

# Source configuration files
source /etc/yiimpoolversion.conf
source /etc/functions.sh
source /etc/yiimpool.conf

# Set variables
STRATUM_DIR="$STORAGE_ROOT/yiimp/site/stratum"
FUNCTIONFILE="daemonbuilder.sh"
TAG="$VERSION"

# Display banner
term_art

print_header "Berkeley DB Build Environment Setup"

# DaemonBuilder (utils/source.sh, utils/upgrade.sh) links coins against
# $STORAGE_ROOT/daemon_builder/{berkeley/db4,db5,db5.3,db6.2,openssl}.
# Older installers put them in $STORAGE_ROOT/berkeley and $STORAGE_ROOT/openssl,
# so coins needing a bundled Berkeley DB or OpenSSL could not find them.
DB_PREFIX="$STORAGE_ROOT/daemon_builder"
BUILD_TMP="$STORAGE_ROOT/yiimp/yiimp_setup/tmp"
LEGACY_CFLAGS="-O2 $(legacy_cflags)"

print_status "Initializing build environment..."
sudo mkdir -p "$BUILD_TMP" "$DB_PREFIX/berkeley"

build_bdb 4.8  https://download.oracle.com/berkeley-db/db-4.8.30.NC.tar.gz \
    12edc0df75bf9abd7f82f821795bcee50f42cb2e5f76a6a281b85732798364ef db4
build_bdb 5.1  https://download.oracle.com/berkeley-db/db-5.1.29.tar.gz \
    a943cb4920e62df71de1069ddca486d408f6d7a09ddbbb5637afe7a229389182 db5
build_bdb 5.3  https://download.oracle.com/berkeley-db/db-5.3.28.tar.gz \
    e0a992d740709892e81f9d93f06daf305cf73fb81b545afe72478043172c3628 db5.3
build_bdb 6.2  https://download.oracle.com/berkeley-db/db-6.2.32.tar.gz \
    a9c5e2b004a5777aa03510cfe5cd766a4a3b777713406b02809c17c8e0e7a8fb db6.2
build_bdb 18.1 https://download.oracle.com/berkeley-db/db-18.1.40.tar.gz \
    0cecb2ef0c67b166de93732769abdeba0555086d51de1090df325e18ee8da9c8 db18

# Pools installed by older versions: point the old locations at the new ones.
for old in db4 db5.1:db5 db5.3 db6.2 db18; do
    from="${old%%:*}"; to="${old##*:}"
    if [ -d "$STORAGE_ROOT/berkeley/$from" ] && [ ! -e "$DB_PREFIX/berkeley/$to" ]; then
        sudo ln -s "$STORAGE_ROOT/berkeley/$from" "$DB_PREFIX/berkeley/$to"
    fi
done

print_header "OpenSSL 1.0.2g (legacy coins)"
if [ -f "$DB_PREFIX/openssl/lib/libssl.a" ]; then
    print_info "Already installed in $DB_PREFIX/openssl"
elif [ -d "$STORAGE_ROOT/openssl/lib" ]; then
    sudo ln -s "$STORAGE_ROOT/openssl" "$DB_PREFIX/openssl"
    print_info "Linked existing $STORAGE_ROOT/openssl"
else
    cd "$BUILD_TMP" || exit 1
    fetch_verified https://www.openssl.org/source/old/1.0.2/openssl-1.0.2g.tar.gz ""
    hide_output sudo tar -xzf openssl-1.0.2g.tar.gz
    cd openssl-1.0.2g || exit 1
    hide_output sudo ./config --prefix="$DB_PREFIX/openssl" --openssldir="$DB_PREFIX/openssl" shared zlib
    hide_output sudo make
    hide_output sudo make install_sw
    cd "$BUILD_TMP" || exit 1
    sudo rm -rf openssl-1.0.2g.tar.gz openssl-1.0.2g
    print_success "OpenSSL 1.0.2g installed in $DB_PREFIX/openssl"
fi

print_header "BLS Signatures"
if [ -f /usr/local/include/bls.hpp ] || [ -d /usr/local/include/bls ]; then
    print_info "Already installed"
else
    cd "$BUILD_TMP" || exit 1
    fetch_verified https://github.com/codablock/bls-signatures/archive/v20181101.zip ""
    hide_output sudo unzip -q -o v20181101.zip
    cd bls-signatures-20181101 || exit 1
    hide_output sudo cmake .
    hide_output sudo make install -j"$(nproc)"
    cd "$BUILD_TMP" || exit 1
    sudo rm -rf v20181101.zip bls-signatures-20181101
    print_success "BLS signatures installed"
fi

print_header "Blocknotify Setup"
print_status "Configuring blocknotify script..."
if [[ ("$wireguard" == "true") ]]; then
    source $STORAGE_ROOT/yiimp/.wireguard.conf
    echo '#!/bin/bash
#####################################################
# Created by Afiniel for Yiimpool use
#####################################################
blocknotify '""''"${DBInternalIP}"''""':$1 $2 $3' | sudo -E tee /usr/bin/blocknotify.sh >/dev/null 2>&1
else
    echo '#!/bin/bash
#####################################################
# Created by Afiniel for Yiimpool use
#####################################################
blocknotify 127.0.0.1:$1 $2 $3' | sudo -E tee /usr/bin/blocknotify.sh >/dev/null 2>&1
fi
sudo chmod +x /usr/bin/blocknotify.sh
print_success "Blocknotify script configured successfully"

print_header "DaemonBuilder Installation"
print_status "Setting up DaemonBuilder..."
cd $HOME/Yiimpoolv1/daemon_builder || exit 1
sudo mkdir -p conf
sudo cp -r $HOME/Yiimpoolv1/daemon_builder/utils/* $STORAGE_ROOT/daemon_builder
sudo cp -r $HOME/Yiimpoolv1/daemon_builder/conf/daemonbuilder.sh /etc/
sudo cp -r $HOME/Yiimpoolv1/daemon_builder/utils/addport.sh /usr/bin/addport
sudo chmod +x $STORAGE_ROOT/daemon_builder/*
sudo chmod +x /usr/bin/addport

print_status "Creating DaemonBuilder command..."
echo '#!/usr/bin/env bash
source /etc/yiimpooldonate.conf
source /etc/yiimpool.conf
source /etc/functions.sh
cd $STORAGE_ROOT/daemon_builder || exit 1
bash start.sh
cd ~' | sudo -E tee /usr/bin/daemonbuilder >/dev/null 2>&1
sudo chmod +x /usr/bin/daemonbuilder

print_status "Setting up configuration directory..."
if [ ! -d "$STORAGE_ROOT/daemon_builder/conf" ]; then
    sudo mkdir -p $STORAGE_ROOT/daemon_builder/conf
fi

print_status "Creating info.sh configuration..."
CURRENT_USER=$(whoami)
echo '#!/bin/sh
USERSERVER='"${CURRENT_USER}"'
VERSION='"${TAG}"'

PATH_STRATUM='"${STRATUM_DIR}"'
FUNCTION_FILE='"${FUNCTIONFILE}"'

BTCDON='"${BTCDON}"'
LTCDON='"${LTCDON}"'
ETHDON='"${ETHDON}"'
DOGEDON='"${DOGEDON}"'' | sudo -E tee $STORAGE_ROOT/daemon_builder/conf/info.sh >/dev/null 2>&1
sudo chmod +x $STORAGE_ROOT/daemon_builder/conf/info.sh

print_header "Installation Summary"
print_info "Berkeley DB Versions: 4.8, 5.1, 5.3, 6.2, 18 (in $DB_PREFIX/berkeley)"
print_info "OpenSSL Version: 1.0.2g"
print_info "BLS Signatures: v20181101"
print_info "DaemonBuilder: Configured"
print_info "Blocknotify: Installed"
print_success "Berkeley DB and components installation completed successfully"

print_divider

cd $HOME/Yiimpoolv1/yiimp_single || exit 1