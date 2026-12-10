#!/usr/bin/env bash

##################################################################################
# This is the entry point for configuring the system.
# Source https://mailinabox.email/ https://github.com/mail-in-a-box/mailinabox
# Updated by Afiniel for yiimpool use...
##################################################################################

export TERM=xterm

source /etc/functions.sh
source /etc/yiimpool.conf

if [[ ! -e "$STORAGE_ROOT/yiimp/" ]]; then
    sudo mkdir -p "$STORAGE_ROOT/yiimp/"
fi
sudo cp -r /tmp/.yiimp.conf "$STORAGE_ROOT/yiimp/"
source "$STORAGE_ROOT/yiimp/.yiimp.conf"

# source $HOME/Yiimpoolv1/yiimp_single/.wireguard.install.cnf

set -eu -o pipefail

function on_install_error {
    read -r line file <<< "$(caller)"
    echo "An error occurred in line $line of file $file:" >&2
    sed "${line}q;d" "$file" >&2
}
trap on_install_error ERR

term_art
print_header "Remote Stratum System Configuration"

# Set timezone to UTC
print_status "Setting timezone to UTC..."
if [ ! -f /etc/timezone ]; then
    sudo bash -c 'echo "Etc/UTC" > /etc/timezone'
    restart_service rsyslog
fi

hide_output sudo apt-get install -y software-properties-common build-essential

# CertBot

if is_ubuntu; then
    print_status "Installing CertBot (snap)..."
    hide_output sudo apt install -y snapd
    hide_output sudo snap install core
    hide_output sudo snap refresh core
    hide_output sudo snap install --classic certbot
    if [ ! -e /usr/bin/certbot ]; then
        sudo ln -s /snap/bin/certbot /usr/bin/certbot
    fi
    print_success "CertBot installed."

elif is_debian; then
    print_status "Installing CertBot..."
    hide_output sudo apt install -y certbot
    print_success "CertBot installed."
fi

#if is_ubuntu; then
#    echo
#    echo -e "$MAGENTA Detected$GREEN Distro $DISTRO $RED installing requirements.. ${NC}"
#    hide_output sudo apt install -y snapd
#    hide_output sudo snap install bitcoin-core
#    echo -e "$GREEN Completed${NC}"
#fi

print_status "Installing MariaDB..."

if [ ! -d /etc/apt/keyrings ]; then
    sudo mkdir -p /etc/apt/keyrings
fi

if [ ! -f /etc/apt/keyrings/mariadb.gpg ]; then
    print_status "Downloading MariaDB signing key..."
    sudo curl -fsSL https://mariadb.org/mariadb_release_signing_key.pgp | sudo gpg --dearmor -o /etc/apt/keyrings/mariadb.gpg
fi

REPO_LINE=""
if ! is_ubuntu && ! is_debian; then
    print_error "Unsupported OS for MariaDB repository (DISTRO=$DISTRO). Supported: ${SUPPORTED_OS_TEXT}"
    exit 1
fi
REPO_LINE=$(mariadb_repo_line)

echo "$REPO_LINE" | sudo tee /etc/apt/sources.list.d/mariadb.list >/dev/null
print_success "MariaDB repository configured."
hide_output sudo apt-get update
prepare_apt_for_install

if [ ! -f /boot/grub/menu.lst ]; then
    apt_get_quiet upgrade
else
    sudo rm /boot/grub/menu.lst
    sudo update-grub-legacy-ec2 -y
    apt_get_quiet upgrade
fi

apt_get_quiet dist-upgrade
apt_get_quiet autoremove

prepare_apt_for_install

print_status "Installing base system packages..."
hide_output sudo apt install -y python3 python3-dev python3-pip \
    wget curl git sudo coreutils bc \
    haveged pollinate unzip \
    unattended-upgrades cron ntpdate fail2ban screen rsyslog lolcat nginx
print_success "Base system packages installed."

print_status "Initializing system random number generator..."
hide_output dd if=/dev/random of=/dev/urandom bs=1 count=32 2>/dev/null
hide_output sudo pollinate -q -r
print_success "Random number generator initialized."

print_status "Initializing UFW Firewall..."
set +eu +o pipefail
if [ -z "${DISABLE_FIREWALL:-}" ]; then
    hide_output sudo apt-get install -y ufw
    print_status "Allowing incoming connections to SSH, HTTP, and HTTPS..."
    ufw_allow ssh
    sleep 0.5
    print_success "SSH port: OPEN"
    sleep 0.5
    ufw_allow http
    print_success "HTTP port: OPEN"
    sleep 0.5
    ufw_allow https
    print_success "HTTPS port: OPEN"

    SSH_PORT=$(sshd -T 2>/dev/null | grep "^port " | sed "s/port //")
    if [ ! -z "$SSH_PORT" ] && [ "$SSH_PORT" != "22" ]; then
        print_status "Opening alternate SSH port: $SSH_PORT"
        ufw_allow $SSH_PORT
        sleep 0.5
        print_success "Alternate SSH port $SSH_PORT: OPEN"
        ufw_allow http
        sleep 0.5
        ufw_allow https
        sleep 0.5
    fi

    hide_output sudo ufw --force enable
    print_success "UFW Firewall enabled."
fi
set -eu -o pipefail

print_status "Installing YiiMP required system packages..."
if [ -f /usr/sbin/apache2 ]; then
    print_status "Removing Apache..."
    hide_output sudo apt-get -y purge apache2 apache2-*
    hide_output sudo apt-get -y --purge autoremove
fi

hide_output sudo apt-get update

print_header "Installing PHP ${PHP_VERSION}"
print_status "Adding PHP repository (packages.sury.org)"
if ! add_php_repository; then
    print_error "Cannot continue without PHP ${PHP_VERSION}."
    exit 1
fi
print_success "PHP repository ready"

# Versioned modules only (see yiimp_single/system.sh).
P="php${PHP_VERSION}"
hide_output sudo apt-get install -y "$P" "$P-fpm" "$P-opcache" "$P-common" "$P-cli" "$P-cgi" "$P-gd" \
    "$P-mysql" "$P-curl" "$P-intl" "$P-xsl" "$P-zip" "$P-mbstring" "$P-memcache" "$P-memcached"
apt_install_available "$P-imap" "$P-pspell" "$P-sqlite3" "$P-tidy" "$P-xmlrpc" "$P-imagick" "$P-gettext" \
    php-pear php-auth-sasl mcrypt imagemagick memcached
apt_install_available fail2ban python3 python3-dev python3-pip curl git sudo coreutils pollinate unzip \
    unattended-upgrades cron pwgen libgmp-dev libcurl4-gnutls-dev libkrb5-dev libldap2-dev libidn11-dev \
    gnutls-dev librtmp-dev build-essential libtool autotools-dev automake pkg-config libevent-dev \
    bsdmainutils libssl-dev cmake gnupg2 ca-certificates lsb-release nginx libsodium-dev libnghttp2-dev \
    libssh2-1 libssh2-1-dev libpsl-dev libssh-dev libbrotli-dev ntpsec-ntpdate
if is_debian; then
    apt_install_available certbot
fi

sudo systemctl enable --now "php${PHP_VERSION}-fpm" >/dev/null 2>&1

print_status "Setting PHP ${PHP_VERSION} as the system default..."
if ! update-alternatives --list php 2>/dev/null | grep -q "/usr/bin/php${PHP_VERSION}"; then
    sudo update-alternatives --install /usr/bin/php php "/usr/bin/php${PHP_VERSION}" "${PHP_VERSION//./}"
fi
sudo update-alternatives --set php "/usr/bin/php${PHP_VERSION}"
print_success "PHP ${PHP_VERSION} set as default."

print_status "Cloning YiiMP repository..."
hide_output sudo git clone "${YiiMPRepo}" "$STORAGE_ROOT/yiimp/yiimp_setup/yiimp"
print_success "YiiMP repository cloned."

print_status "Restarting nginx..."
hide_output sudo service nginx restart
sleep 0.5

print_success "Remote stratum system configuration complete."

set +eu +o pipefail
exit 0
