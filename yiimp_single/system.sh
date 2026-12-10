#!/usr/bin/env bash

##################################################################################
# This is the entry point for configuring the system.
# Source https://mailinabox.email/ https://github.com/mail-in-a-box/mailinabox
# Updated by Afiniel for yiimpool use...
##################################################################################

clear
source /etc/functions.sh
source /etc/yiimpool.conf

# Guard: .yiimp.conf is created later in the install — only source if it exists
if [ -f "$STORAGE_ROOT/yiimp/.yiimp.conf" ]; then
    source "$STORAGE_ROOT/yiimp/.yiimp.conf"
fi

set -eu -o pipefail

function on_install_error {
    read line file <<<$(caller)
    echo "An error occurred in line $line of file $file:" >&2
    sed "${line}q;d" "$file" >&2
}
trap on_install_error ERR

term_art
print_header "System Configuration"
print_info "Starting system configuration..."

# Set timezone to UTC
print_header "Setting TimeZone"
if [ "$(cat /etc/timezone 2>/dev/null)" != "UTC" ]; then
    print_status "Setting timezone to UTC"
    sudo timedatectl set-timezone UTC
    restart_service rsyslog
fi
print_success "Timezone set to UTC"

print_status "Installing common packages"
hide_output sudo apt install -y software-properties-common build-essential gnupg2
print_success "Common packages installed"

# CertBot
print_header "Installing CertBot"
if is_ubuntu; then
    print_status "Installing CertBot via Snap for Ubuntu $DISTRO"
    hide_output sudo apt install -y snapd
    hide_output sudo snap install core
    hide_output sudo snap refresh core
    hide_output sudo snap install --classic certbot
    # Only create symlink if it doesn't already exist
    if [ ! -e /usr/bin/certbot ]; then
        sudo ln -s /snap/bin/certbot /usr/bin/certbot
    fi
    print_success "CertBot installation complete"
elif is_debian; then
    print_status "Installing CertBot for Debian $DISTRO"
    hide_output sudo apt install -y certbot
    print_success "CertBot installation complete"
fi

print_header "Installing MariaDB"

# Create directory for keys if it doesn't exist
if [ ! -d /etc/apt/keyrings ]; then
    sudo mkdir -p /etc/apt/keyrings
fi

# Download and add the MariaDB signing key
if [ ! -f /etc/apt/keyrings/mariadb.gpg ]; then
    print_status "Downloading MariaDB signing key"
    sudo curl -fsSL https://mariadb.org/mariadb_release_signing_key.pgp | sudo gpg --dearmor -o /etc/apt/keyrings/mariadb.gpg
fi

REPO_LINE=""
if ! is_ubuntu && ! is_debian; then
    print_error "Unsupported OS for MariaDB repository (DISTRO=$DISTRO). Supported: ${SUPPORTED_OS_TEXT}"
    exit 1
fi
REPO_LINE=$(mariadb_repo_line)

# Write MariaDB repository to a dedicated sources list file
echo "$REPO_LINE" | sudo tee /etc/apt/sources.list.d/mariadb.list >/dev/null
print_success "MariaDB repository setup complete"


export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a

#prepare_apt_for_install

# Installer hang some time from here TODO: Fix this.

print_header "Updating System"

hide_output sudo apt-get update
hide_output sudo -E apt-get upgrade -y
hide_output sudo -E apt-get dist-upgrade -y
hide_output sudo -E apt-get autoremove -y

print_success "System updated"

# prepare_apt_for_install

print_header "Installing Base System Packages"

hide_output sudo apt install -y python3 python3-dev python3-pip
hide_output sudo apt install -y coreutils bc
hide_output sudo apt install -y haveged pollinate unzip
# ntp (classic) conflicts with systemd-timesyncd on Ubuntu 24.04+ (time-daemon); ntpdate is enough for one-shot syncs.
hide_output sudo apt install -y unattended-upgrades cron ntpdate fail2ban screen rsyslog nginx haproxy supervisor

print_success "Base system packages installed"

print_header "Initializing System Random Number Generator"
# dd to /dev/urandom is a no-op on modern kernels (3.17+); pollinate handles seeding
hide_output sudo pollinate -q -r
print_success "Random number generator initialized"

print_header "Initializing UFW Firewall"
set +eu +o pipefail
if [ -z "${DISABLE_FIREWALL:-}" ]; then
    hide_output sudo apt-get install -y ufw

    print_status "Configuring firewall rules..."
    ufw_allow ssh
    print_success "SSH port opened"

    ufw_allow http
    print_success "HTTP port opened"

    ufw_allow https
    print_success "HTTPS port opened"

    SSH_PORT=$(sshd -T 2>/dev/null | grep "^port " | sed "s/port //")
    if [ -n "$SSH_PORT" ] && [ "$SSH_PORT" != "22" ]; then
        print_status "Opening alternate SSH port: $SSH_PORT"
        ufw_allow "$SSH_PORT"
        print_success "Alternate SSH port opened"
    fi

    hide_output sudo ufw --force enable
    print_success "Firewall enabled and configured"
fi
set -eu -o pipefail

print_header "Installing YiiMP Required Packages"
if [ -f /usr/sbin/apache2 ]; then
    print_status "Removing Apache..."
    hide_output sudo apt-get -y purge apache2 apache2-*
    hide_output sudo apt-get -y --purge autoremove
    print_success "Apache removed"
fi

print_header "Installing PHP ${PHP_VERSION}"

print_status "Adding PHP repository (packages.sury.org)"
if ! add_php_repository; then
    print_error "Cannot continue without PHP ${PHP_VERSION}."
    exit 1
fi
print_success "PHP repository ready"

print_header "Installing PHP ${PHP_VERSION} packages"
# Versioned modules only: unversioned php-* packages pull in the newest PHP
# and a second php-fpm next to the one nginx is configured for (issue #51).
P="php${PHP_VERSION}"
hide_output sudo apt-get install -y "$P" "$P-fpm" "$P-opcache" "$P-common" "$P-cli" "$P-cgi" "$P-gd" \
    "$P-mysql" "$P-curl" "$P-intl" "$P-xsl" "$P-zip" "$P-mbstring" "$P-memcache" "$P-memcached"
apt_install_available "$P-imap" "$P-pspell" "$P-sqlite3" "$P-tidy" "$P-xmlrpc" "$P-imagick" "$P-gettext" \
    php-pear php-auth-sasl mcrypt imagemagick memcached

print_status "Installing system and build packages"
apt_install_available fail2ban python3 python3-dev python3-pip coreutils pollinate unzip unattended-upgrades cron \
    pwgen libgmp-dev libcurl4-gnutls-dev libkrb5-dev libldap2-dev libidn11-dev gnutls-dev librtmp-dev \
    build-essential libtool autotools-dev automake pkg-config libevent-dev bsdmainutils libssl-dev \
    cmake gnupg2 ca-certificates lsb-release nginx libsodium-dev libnghttp2-dev libssh2-1 libssh2-1-dev \
    libpsl-dev libssh-dev libbrotli-dev
# Time sync: ntpdate was retired in newer releases; systemd-timesyncd is the default there.
apt_install_available ntpsec-ntpdate || true

print_success "PHP ${PHP_VERSION} packages installed"

print_header "Installing phpMyAdmin"
_pma_dir=$(mktemp -d)
print_status "Downloading phpMyAdmin..."
hide_output sudo wget -q -P "$_pma_dir" https://www.phpmyadmin.net/downloads/phpMyAdmin-latest-all-languages.tar.gz
print_status "Extracting phpMyAdmin..."
hide_output sudo tar xzf "$_pma_dir/phpMyAdmin-latest-all-languages.tar.gz" -C "$_pma_dir"
sudo rm "$_pma_dir/phpMyAdmin-latest-all-languages.tar.gz"
# Remove existing installation so mv replaces rather than nests inside it
if [ -d /usr/share/phpmyadmin ]; then
    sudo rm -rf /usr/share/phpmyadmin
fi
sudo mv "$_pma_dir"/phpMyAdmin-*-all-languages /usr/share/phpmyadmin
sudo rm -rf "$_pma_dir"
sudo mkdir -p /usr/share/phpmyadmin/tmp
sudo chown -R www-data:www-data /usr/share/phpmyadmin/tmp
sudo chmod 755 /usr/share/phpmyadmin/tmp
print_success "phpMyAdmin installation complete"

print_header "Setting PHP Version"
# Register php${PHP_VERSION} first if not already registered, then set as default
if ! update-alternatives --list php 2>/dev/null | grep -q "/usr/bin/php${PHP_VERSION}"; then
    sudo update-alternatives --install /usr/bin/php php "/usr/bin/php${PHP_VERSION}" "${PHP_VERSION//./}"
fi
sudo update-alternatives --set php "/usr/bin/php${PHP_VERSION}"
print_success "PHP version set to ${PHP_VERSION}"

print_header "Cloning YiiMP Repository"

hide_output sudo git clone "${YiiMPRepo}" "$STORAGE_ROOT/yiimp/yiimp_setup/yiimp"

print_success "YiiMP repository cloned successfully"

print_header "starting services"

hide_output sudo systemctl start nginx
hide_output sudo systemctl start php${PHP_VERSION}-fpm

print_success "services started"
# restart_service nginx

set +eu +o pipefail
cd "$HOME/Yiimpoolv1/yiimp_single" || exit 1