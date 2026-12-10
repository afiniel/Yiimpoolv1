#!/usr/bin/env bash

#
# Author: Afiniel
# Date: 2023-01-12
# 
# Description: This install all requirements for DaemonBuilder.
#

source /etc/functions.sh
source /etc/yiimpool.conf
source $STORAGE_ROOT/yiimp/.yiimp.conf

set -eu -o pipefail

function on_install_error {
	read line file <<<$(caller)
	echo "An error occurred in line $line of file $file:" >&2
	sed "${line}q;d" "$file" >&2
}
trap on_install_error ERR

term_art

print_header "DaemonBuilder Requirements Setup"

print_status "Setting up DaemonBuilder utilities..."
cd $HOME/Yiimpoolv1/daemon_builder || exit 1
hide_output sudo cp -r $HOME/Yiimpoolv1/daemon_builder/utils/screen-scrypt-daemonbuilder.sh /etc/
hide_output sudo chmod +x /etc/screen-scrypt-daemonbuilder.sh
print_success "DaemonBuilder utilities configured"

print_header "Installing All Required Packages"

print_status "Updating package lists..."
hide_output sudo apt-get update
hide_output sudo apt-get -y upgrade

print_status "Installing all required packages..."
DAEMONBUILDER_PACKAGES=(
    "build-essential"
    "cmake"
    "ccache"
    "pkg-config"
    "autotools-dev"
    "automake"
    "libtool"
    
    "p7zip-full"
    "unzip"
    "curl"
    "zlib1g-dev"
    
    "libssl-dev"
    "libevent-dev"
    "libseccomp-dev"
    "libcap-dev"
    "bsdmainutils"
    
    "libboost-all-dev"
    "libboost-chrono-dev"
    "libboost-date-time-dev"
    "libboost-filesystem-dev"
    "libboost-locale-dev"
    "libboost-program-options-dev"
    "libboost-regex-dev"
    "libboost-serialization-dev"
    "libboost-system-dev"
    "libboost-thread-dev"
    
    "libleveldb-dev"
    "libdb5.3"
    "libdb5.3++"
    "libdb5.3++-dev"
    "libdb-dev"
    "libsqlite3-dev"

    "libzmq5"
    "libzmq3-dev"
    "libminiupnpc-dev"
    "libnatpmp-dev"
    "libunbound-dev"
    "libpgm-dev"
    
    
    "libprotobuf-dev"
    "protobuf-compiler"
    "bison"
    "libgmp-dev"
    "libsodium-dev"
    "libunwind8-dev"
    "liblzma-dev"
    "libreadline-dev"
    "libldns-dev"
    "libexpat1-dev"
    "libhidapi-dev"
    "libusb-1.0-0-dev"
    "libudev-dev"
    
    
    "libqrencode-dev"
    "default-libmysqlclient-dev"
    "libnghttp2-dev"
    "librtmp-dev"
    "libssh2-1"
    "libssh2-1-dev"
    "libldap2-dev"
    "libidn11-dev"
    "libpsl-dev"
    "systemtap-sdt-dev"
    
)

# Coins are built headless (--without-gui), so no Qt/GUI packages are needed.
# Packages a release no longer ships are skipped with a warning.
apt_install_available "${DAEMONBUILDER_PACKAGES[@]}"

print_success "All packages installed successfully"

print_header "Installation Summary"
print_info "Core Development Tools: Installed"
print_info "Database Dependencies: Configured"
print_info "System Libraries: Complete"
print_info "Build Essentials: Ready"
print_success "DaemonBuilder requirements installation completed"

print_divider

set +eu +o pipefail
cd $HOME/Yiimpoolv1/daemon_builder || exit 1
source $HOME/Yiimpoolv1/daemon_builder/berkeley.sh