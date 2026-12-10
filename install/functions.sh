#!/bin/bash

##############################################
#											 #
# Current Modified by Afiniel (2022-06-06)   #
# Updated by Afiniel (2022-08-01)			 #
# 											 #
##############################################

if [ -r /etc/yiimpoolversion.conf ]; then
	source /etc/yiimpoolversion.conf
fi

ESC_SEQ="\x1b["
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[1;34m'
MAGENTA='\033[1;35m'
CYAN='\033[0;36m'
NC='\033[0m'

function spinner {
    local pid=$!
    local delay=0.35
    local spinstr='|/-\'
    while [ "$(ps a | awk '{print $1}' | grep $pid)" ]; do
        local temp=${spinstr#?}
        printf " [%c]  " "$spinstr"
        local spinstr=$temp${spinstr%"$temp"}
        sleep $delay
        printf "\b\b\b\b\b\b"
    done
    printf "    \b\b\b\b"
}

# terminal art end screen.

function install_end_message() {

  clear

  # Define color codes (avoid hardcoding in the function)
  RED='\033[0;31m'
  GREEN='\033[0;32m'
  YELLOW='\033[0;33m'
  BOLD_YELLOW='\033[1;33m'
  CYAN='\033[0;36m'
  BOLD_CYAN='\033[1;36m'
  NC='\033[0m'  # Reset color

  echo "Yiimp Installation Complete!"
  echo

  figlet -f slant -w 100 "Success"

  echo -e "${BOLD_GREEN}**Yiimp Version:**${NC} $VERSION"
  echo

  echo -e "${BOLD_CYAN}**Database Information:**${NC}"
  echo "  - Login credentials are saved securely in ~/.my.cnf"
  echo

  echo -e "${BOLD_CYAN}**Pool and Admin Panel Access:**${NC}"
  echo "  - Pool: http://$server_name"
  echo "  - Admin Panel: http://$server_name/site/AdminPanel"
  echo "  - phpMyAdmin: http://$server_name/phpmyadmin"
  echo

  echo -e "${BOLD_CYAN}**Customization:**${NC}"
  echo "  - To modify the admin panel URL (currently set to '$admin_panel'):"
  echo "    - Edit ${BOLD_YELLOW}/var/web/yaamp/modules/site/SiteController.php${NC}"
  echo "    - Update line 11 with your desired URL"
  echo

  echo -e "${BOLD_CYAN}**Security Reminders:**${NC}"
  echo "  - Update public keys and wallet addresses in ${BOLD_YELLOW}/var/web/serverconfig.php${NC}"
  echo "  - Replace placeholder private keys in ${BOLD_YELLOW}/etc/yiimp/keys.php${NC} with your actual keys"
  echo "    - ${RED}Never share your private keys with anyone!${NC}"
  echo

  echo -e "${BOLD_YELLOW}**Next Steps:**${NC}"
  echo "  1. Reboot your server to finalize the installation process. ( ${RED}reboot${NC} )"
  echo "  2. Secure your installation by following best practices for server security."
  echo

  echo "Thank you for using the Yiimp Installer Script Fork by Afiniel!"

}


function term_art() {
  clear

  # Define color codes
  RED='\033[0;31m'
  GREEN='\033[0;32m'
  YELLOW='\033[0;33m'
  BOLD_YELLOW='\033[1;33m'
  CYAN='\033[0;36m'
  BOLD_CYAN='\033[1;36m'
  NC='\033[0m'  # No Color

  center_text() {
      local text="$1"
      local width=$(tput cols)
      local padding=$(( (width - ${#text}) / 2 ))
      printf "%${padding}s%s\n" "" "$text"
  }

  # Calculate centered text with dashes for a modern border
  num_cols=$(tput cols)
  half_cols=$((num_cols / 2))
  box_width=40
  offset=$(( (num_cols - box_width) / 2 )) 

  if [ "$offset" -lt 0 ]; then
    offset=0
  fi

  printf "%${offset}s" " "
  echo -e "${BOLD_YELLOW}╔══════════════════════════════════════════╗${NC}"
  printf "%${offset}s" " "
  echo -e "${BOLD_YELLOW}║${NC}          ${BOLD_CYAN}Yiimp Installer Script${NC}          ${BOLD_YELLOW}║${NC}"
  printf "%${offset}s" " "
  echo -e "${BOLD_YELLOW}║${NC}            ${BOLD_CYAN}Fork By Afiniel!${NC}              ${BOLD_YELLOW}║${NC}"
  printf "%${offset}s" " "
  echo -e "${BOLD_YELLOW}╚══════════════════════════════════════════╝${NC}"

  echo
  center_text "Welcome to the Yiimp Installer!"
  echo
  echo -e "${BOLD_CYAN}This script will install:${NC}"
  echo
  echo -e "  ${GREEN}•${NC} MySQL for database management"
  echo -e "  ${GREEN}•${NC} Nginx web server with PHP for Yiimp operation"
  echo -e "  ${GREEN}•${NC} MariaDB as the database backend"
  echo
  echo -e "${BOLD_CYAN}Version:${NC} ${GREEN}${VERSION:-"unknown"}${NC}"
  echo
}

function term_yiimpool {
  clear

  # Consistent color definitions (assuming you use the same ones from the main script)
  YIIMP_CYAN="\e[36m"
  YIIMP_YELLOW="\e[33m"
  YIIMP_GREEN="\e[32m"
  YIIMP_RESET="\e[0m"

  # Center-aligned title with a cool ASCII font
  figlet -f slant -w 100 "YiimpooL" | lolcat -p 0.12 -s 50  # Adjust centering and speed as desired

  echo -e "${YIIMP_CYAN}  ----------------|---------------------  "
  echo -e "${YIIMP_YELLOW}  Yiimp Installer Script Fork By Afiniel!  "
  echo -e "${YIIMP_YELLOW}  Version: ${YIIMP_GREEN}$VERSION                   "
  echo -e "${YIIMP_CYAN}  ----------------|---------------------  "
  echo
}


function daemonbuiler_files {
	echo -e "$YELLOW Copy => Copy Daemonbuilder files.  <= ${NC}"
	cd $HOME/Yiimpoolv1
	sudo mkdir -p /etc/utils/daemon_builder
	sudo cp -r utils/start.sh $HOME/utils/daemon_builder
	sudo cp -r utils/menu.sh $HOME/utils/daemon_builder
	sudo cp -r utils/menu2.sh $HOME/utils/daemon_builder
	sudo cp -r utils/menu3.sh $HOME/utils/daemon_builder
	# sudo cp -r utils/errors.sh $HOME/utils/daemon_builder
	sudo cp -r utils/source.sh $HOME/utils/daemon_builder
	sudo cp -r utils/upgrade.sh $HOME/utils/daemon_builder
	# sudo cp -r utils/stratum.sh $HOME/utils
	sleep 0.5
	echo '
	#!/usr/bin/env bash
	source /etc/functions.sh # load our functions
	cd $STORAGE_ROOT/daemon_builder
	bash start.sh
	cd ~
	' | sudo -E tee /usr/bin/daemonbuilder >/dev/null 2>&1
	sudo chmod +x /usr/bin/daemonbuilder
	echo
	echo -e "$GREEN => Complete${NC}"
	sleep 2
}

# Stop unattended-upgrades / apt-daily and wait until dpkg locks are free so installs do not
# block on "Waiting for cache lock" (common right after boot or during security updates).
function prepare_apt_for_install {
	sudo systemctl stop unattended-upgrades.service 2>/dev/null || true
	sudo systemctl stop apt-daily.service 2>/dev/null || true
	sudo systemctl stop apt-daily-upgrade.service 2>/dev/null || true
	local max_wait=600
	local w=0
	if command -v fuser >/dev/null 2>&1; then
		while sudo fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1 \
			|| sudo fuser /var/lib/dpkg/lock >/dev/null 2>&1; do
			sleep 2
			w=$((w + 2))
			if [ "$w" -ge "$max_wait" ]; then
				echo "prepare_apt_for_install: timed out after ${max_wait}s waiting for dpkg lock" >&2
				return 1
			fi
		done
	fi
	return 0
}

function hide_output {
	OUTPUT=$(mktemp)
	"$@" &>"$OUTPUT" &
	local _hpid=$!
	spinner
	wait "$_hpid"
	E=$?
	if [ $E != 0 ]; then
		echo
		echo "FAILED: $*"
		echo -----------------------------------------
		cat $OUTPUT
		echo -----------------------------------------
		exit $E
	fi

	rm -f $OUTPUT
}

# function hide_output {
	# OUTPUT=$(tempfile)
	# $@ &>$OUTPUT &
	# spinner
	# E=$?
	# if [ $E != 0 ]; then
		# echo
		# echo FAILED: $@
		# echo -----------------------------------------
		# cat $OUTPUT
		# echo -----------------------------------------
		# exit $E
	# fi
# 
	# rm -f $OUTPUT
# }


function last_words {
	echo "<-------------------------------------|---------------------------------------->"
	echo
	echo -e "$YELLOW Thank you for using the Yiimpool Installer $GREEN $VERSION             ${NC}"
	echo
	echo -e "$YELLOW To run this installer anytime simply type: $GREEN yiimpool            ${NC}"
	echo -e "$YELLOW Donations for continued support of this script are welcomed at:       ${NC}"
	echo "<-------------------------------------|--------------------------------------->"
	echo -e "$YELLOW                     Donate Wallets:                                   ${NC}"
	echo "<-------------------------------------|--------------------------------------->"
	echo -e "$YELLOW Thank you for using Yiimpool Installer $VERSION fork by Afiniel!      ${NC}"
	echo
	echo -e "$YELLOW =>  To run this installer anytime simply type:$GREEN yiimpool         ${NC}"
	echo -e "$YELLOW =>  Do you want to support me? Feel free to use wallets below:        ${NC}"
	echo "<-------------------------------------|--------------------------------------->"
	echo -e "$YELLOW =>  BTC:$GREEN $BTCDON                                   		 ${NC}"
	echo -e "$YELLOW =>  BCH:$GREEN $BCHDON                                   		 ${NC}"
	echo -e "$YELLOW =>  ETH:$GREEN $ETHDON                                   		 ${NC}"
	echo -e "$YELLOW =>  DOGE:$GREEN $DOGEDON                                 		 ${NC}"
	echo -e "$YELLOW =>  LTC:$GREEN $LTCDON                                   		 ${NC}"
	echo "<-------------------------------------|-------------------------------------->"
	exit 0
}

function package_compile_crypto {

	# Installing Package to compile crypto currency
	echo -e "$MAGENTA => Installing needed Package to compile crypto currency <= ${NC}"

	hide_output sudo apt -y install software-properties-common build-essential
	hide_output sudo apt -y install libtool autotools-dev automake pkg-config libssl-dev libevent-dev bsdmainutils git cmake libboost-all-dev zlib1g-dev libz-dev libseccomp-dev libcap-dev libminiupnpc-dev gettext
	hide_output sudo apt -y install libminiupnpc10 libzmq5
	hide_output sudo apt -y install libcanberra-gtk-module libqrencode-dev libzmq3-dev
	hide_output sudo apt -y install libqt5gui5 libqt5core5a libqt5webkit5-dev libqt5dbus5 qttools5-dev qttools5-dev-tools libprotobuf-dev protobuf-compiler
	hide_output sudo add-apt-repository -y ppa:bitcoin/bitcoin
	hide_output sudo apt update
	hide_output sudo apt -y install libdb4.8-dev libdb4.8++-dev libdb5.3 libdb5.3++
	hide_output sudo apt -y install bison libbison-dev
	hide_output sudo apt -y install libnatpmp-dev libnatpmp1 libqt5waylandclient5 libqt5waylandcompositor5 qtwayland5 systemtap-sdt-dev
	
	hide_output sudo apt-get -y install build-essential libzmq5 \
	libtool autotools-dev automake pkg-config libssl-dev libevent-dev bsdmainutils git cmake libboost-all-dev zlib1g-dev libz-dev \
	libseccomp-dev libcap-dev libminiupnpc-dev gettext libminiupnpc10 libcanberra-gtk-module libqrencode-dev libzmq3-dev \
	libqt5gui5 libqt5core5a libqt5webkit5-dev libqt5dbus5 qttools5-dev qttools5-dev-tools libprotobuf-dev protobuf-compiler
	hide_output sudo apt update
	hide_output sudo apt -y upgrade

	hide_output sudo apt -y install libgmp-dev libunbound-dev libsodium-dev libunwind8-dev liblzma-dev libreadline6-dev libldns-dev libexpat1-dev \
	libpgm-dev libhidapi-dev libusb-1.0-0-dev libudev-dev libboost-chrono-dev libboost-date-time-dev libboost-filesystem-dev \
	libboost-locale-dev libboost-program-options-dev libboost-regex-dev libboost-serialization-dev libboost-system-dev libboost-thread-dev \
	python3 ccache doxygen graphviz default-libmysqlclient-dev libnghttp2-dev librtmp-dev libssh2-1 libssh2-1-dev libldap2-dev libidn11-dev libpsl-dev
}

# Function to check if a package is installed and install it if not
install_if_not_installed() {
  local package="$1"
  if ! command -v "$package" &>/dev/null; then
    echo "Installing $package..."
    hide_output sudo apt install -y "$package"
  else
    echo "$package is already installed."
  fi
}

# Function to check package installation status
function check_package_installed() {
    if ! dpkg -l | grep -q "^ii  $1"; then
        echo "Failed to install package: $1"
        return 1
    fi
}

function apt_get_quiet {
	DEBIAN_FRONTEND=noninteractive hide_output sudo apt-get -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confnew" "$@"
}

function apt_update {
	sudo apt-get update
}

function apt_upgrade {
	hide_output sudo apt-get upgrade -y
}

function apt_dist_upgrade {
	hide_output sudo apt-get dist-upgrade -y
}

function apt_autoremove {
	hide_output sudo apt-get autoremove -y
}

function ufw_allow {
	if [ -z "$DISABLE_FIREWALL" ]; then
		sudo ufw allow $1 >/dev/null
	fi
}

function restart_service {
	hide_output sudo service $1 restart
}

## Dialog Functions ##
function message_box {
	dialog --title "$1" --msgbox "$2" 0 0
}

function input_box {
	# input_box "title" "prompt" "defaultvalue" VARIABLE
	# The user's input will be stored in the variable VARIABLE.
	# The exit code from dialog will be stored in VARIABLE_EXITCODE.
	declare -n result=$4
	declare -n result_code=$4_EXITCODE
	result=$(dialog --stdout --title "$1" --inputbox "$2" 0 0 "$3")
	result_code=$?
}

function input_menu {
	# input_menu "title" "prompt" "tag item tag item" VARIABLE
	# The user's input will be stored in the variable VARIABLE.
	# The exit code from dialog will be stored in VARIABLE_EXITCODE.
	declare -n result=$4
	declare -n result_code=$4_EXITCODE
	local IFS=^$'\n'
	result=$(dialog --stdout --title "$1" --menu "$2" 0 0 0 $3)
	result_code=$?
}

function get_publicip_from_web_service {
	# This seems to be the most reliable way to determine the
	# machine's public IP address: asking a very nice web API
	# for how they see us. Thanks go out to icanhazip.com.
	# See: https://major.io/icanhazip-com-faq/
	#
	# Pass '4' or '6' as an argument to this function to specify
	# what type of address to get (IPv4, IPv6).
	curl -$1 --fail --silent --max-time 15 icanhazip.com 2>/dev/null
}

function get_default_privateip {
	# Return the IP address of the network interface connected
	# to the Internet.
	#
	# Pass '4' or '6' as an argument to this function to specify
	# what type of address to get (IPv4, IPv6).
	#
	# We used to use `hostname -I` and then filter for either
	# IPv4 or IPv6 addresses. However if there are multiple
	# network interfaces on the machine, not all may be for
	# reaching the Internet.
	#
	# Instead use `ip route get` which asks the kernel to use
	# the system's routes to select which interface would be
	# used to reach a public address. We'll use 8.8.8.8 as
	# the destination. It happens to be Google Public DNS, but
	# no connection is made. We're just seeing how the box
	# would connect to it. There many be multiple IP addresses
	# assigned to an interface. `ip route get` reports the
	# preferred. That's good enough for us. See issue #121.
	#
	# With IPv6, the best route may be via an interface that
	# only has a link-local address (fe80::*). These addresses
	# are only unique to an interface and so need an explicit
	# interface specification in order to use them with bind().
	# In these cases, we append "%interface" to the address.
	# See the Notes section in the man page for getaddrinfo and
	# https://discourse.mailinabox.email/t/update-broke-mailinabox/34/9.
	#
	# Also see ae67409603c49b7fa73c227449264ddd10aae6a9 and
	# issue #3 for why/how we originally added IPv6.

	target=8.8.8.8

	# For the IPv6 route, use the corresponding IPv6 address
	# of Google Public DNS. Again, it doesn't matter so long
	# as it's an address on the public Internet.
	if [ "$1" == "6" ]; then target=2001:4860:4860::8888; fi

	# Get the route information.
	route=$(ip -$1 -o route get $target | grep -v unreachable)

	# Parse the address out of the route information.
	address=$(echo $route | sed "s/.* src \([^ ]*\).*/\1/")

	if [[ "$1" == "6" && $address == fe80:* ]]; then
		# For IPv6 link-local addresses, parse the interface out
		# of the route information and append it with a '%'.
		interface=$(echo $route | sed "s/.* dev \([^ ]*\).*/\1/")
		address=$address%$interface
	fi

	echo $address

}


#########################################################
# Supported operating systems
#
# Ubuntu 22.04 / 24.04 / 26.04 LTS and Debian 12 / 13.
# End-of-life releases (Ubuntu 23.04, 25.04, Debian 11) no longer get
# MariaDB, PHP or NGINX repository builds, so installs there fail.
#########################################################

SUPPORTED_OS_TEXT="Ubuntu 22.04, 24.04 or 26.04 LTS, or Debian 12 or 13"

# Sets DISTRO (22, 24, 26, 12 or 13) and DISTRO_CODENAME. Returns 1 if unsupported.
detect_distro() {
	local os_id os_ver
	os_id=$(. /etc/os-release 2>/dev/null && echo "${ID:-}")
	os_ver=$(. /etc/os-release 2>/dev/null && echo "${VERSION_ID:-}")
	DISTRO_CODENAME=$(. /etc/os-release 2>/dev/null && echo "${VERSION_CODENAME:-}")
	DISTRO_NAME=$(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-$os_id $os_ver}")
	case "${os_id}:${os_ver}" in
		ubuntu:22.04) DISTRO=22 ;;
		ubuntu:24.04) DISTRO=24 ;;
		ubuntu:26.04) DISTRO=26 ;;
		debian:12)    DISTRO=12 ;;
		debian:13)    DISTRO=13 ;;
		*) DISTRO=""; return 1 ;;
	esac
	export DISTRO DISTRO_CODENAME DISTRO_NAME
	return 0
}

is_ubuntu() { [[ "${DISTRO:-}" == "22" || "${DISTRO:-}" == "24" || "${DISTRO:-}" == "26" ]]; }
is_debian() { [[ "${DISTRO:-}" == "12" || "${DISTRO:-}" == "13" ]]; }

# Distro codename for third-party apt repositories (jammy, noble, resolute, bookworm, trixie).
distro_codename() {
	if [ -n "${DISTRO_CODENAME:-}" ]; then
		echo "$DISTRO_CODENAME"
	else
		lsb_release -cs 2>/dev/null
	fi
}

# apt source line for the MariaDB 11.8 LTS repository on this distro.
mariadb_repo_line() {
	local family arches
	if is_debian; then
		family=debian; arches="amd64,arm64,ppc64el"
	else
		family=ubuntu; arches="amd64,arm64,ppc64el,s390x"
	fi
	echo "deb [signed-by=/etc/apt/keyrings/mariadb.gpg arch=${arches}] https://mirror.mariadb.org/repo/11.8/${family} $(distro_codename) main"
}

# PHP version for the YiiMP web panel (legacy web/ app).
PHP_VERSION="${PHP_VERSION:-8.1}"

# Adds the packages.sury.org PHP repository (Debian and Ubuntu) and checks
# that php${PHP_VERSION} can be installed from it.
add_php_repository() {
	if ! grep -rqs "packages.sury.org/php" /etc/apt/sources.list.d/; then
		hide_output sudo apt-get install -y apt-transport-https lsb-release ca-certificates curl
		curl -fsSLo /tmp/debsuryorg-archive-keyring.deb https://packages.sury.org/debsuryorg-archive-keyring.deb
		hide_output sudo dpkg -i /tmp/debsuryorg-archive-keyring.deb
		echo "deb [signed-by=/usr/share/keyrings/debsuryorg-archive-keyring.gpg] https://packages.sury.org/php/ $(distro_codename) main" | \
			sudo tee /etc/apt/sources.list.d/php.list >/dev/null
	fi
	hide_output sudo apt-get update
	if ! apt-cache show "php${PHP_VERSION}-fpm" >/dev/null 2>&1; then
		print_error "php${PHP_VERSION} is not available from packages.sury.org for $(distro_codename)."
		return 1
	fi
	return 0
}

# Install the listed packages that this OS provides and warn about the rest,
# so one renamed or retired package does not abort the whole install.
apt_install_available() {
	local pkg
	local -a avail=() missing=()
	for pkg in "$@"; do
		if apt-cache show "$pkg" >/dev/null 2>&1; then
			avail+=("$pkg")
		else
			missing+=("$pkg")
		fi
	done
	if [ ${#missing[@]} -gt 0 ]; then
		print_warning "Skipping packages not available on this OS: ${missing[*]}"
	fi
	if [ ${#avail[@]} -gt 0 ]; then
		hide_output sudo apt-get install -y "${avail[@]}"
	fi
	return 0
}

# Extra C flags for old C code (Berkeley DB, coin daemons) on new compilers:
# GCC 14 made implicit declarations errors, which breaks configure checks.
legacy_cflags() {
	local v
	v=$(gcc -dumpversion 2>/dev/null | cut -d. -f1)
	if [ "${v:-0}" -ge 14 ]; then
		echo "-std=gnu17 -fpermissive"
	else
		echo "-std=gnu17"
	fi
}

#########################################################
# DaemonBuilder dependency builds (used by daemon_builder/berkeley.sh)
# Callers set DB_PREFIX, BUILD_TMP and LEGACY_CFLAGS.
#########################################################

# fetch_verified <url> <sha256|"">: download over HTTPS and check the checksum.
fetch_verified() {
	local url="$1" sum="$2" file
	file=$(basename "$url")
	hide_output sudo curl -fsSL --retry 3 -o "$file" "$url"
	if [ -n "$sum" ] && ! echo "${sum}  ${file}" | sha256sum -c --status; then
		print_error "Checksum mismatch for ${file}; refusing to build it."
		sudo rm -f "$file"
		exit 1
	fi
}

# build_bdb <version> <url> <sha256> <install dir name>
build_bdb() {
	local ver="$1" url="$2" sum="$3" dest="$4"
	local file src h
	file=$(basename "$url")
	src="${file%.tar.gz}"
	print_header "Berkeley DB ${ver}"
	if [ -f "$DB_PREFIX/berkeley/$dest/lib/libdb_cxx.a" ]; then
		print_info "Already installed in $DB_PREFIX/berkeley/$dest"
		return 0
	fi
	cd "$BUILD_TMP" || exit 1
	fetch_verified "$url" "$sum"
	hide_output sudo tar -xzf "$file"
	# GCC defines __atomic_compare_exchange as a builtin; rename BDB's own.
	for h in "$src/dbinc/atomic.h" "$src/src/dbinc/atomic.h"; do
		if [ -f "$h" ] && [ "$ver" != "18.1" ]; then
			sudo sed -i 's/__atomic_compare_exchange/__atomic_compare_exchange_db/g' "$h"
		fi
	done
	cd "$src/build_unix" || exit 1
	hide_output sudo env CFLAGS="$LEGACY_CFLAGS" ../dist/configure --enable-cxx --disable-shared --with-pic \
		--prefix="$DB_PREFIX/berkeley/$dest"
	hide_output sudo make -j"$(nproc)"
	hide_output sudo make install
	cd "$BUILD_TMP" || exit 1
	sudo rm -rf "$file" "$src"
	print_success "Berkeley DB ${ver} installed in $DB_PREFIX/berkeley/$dest"
}

# Yiimpool functions

#########################################################
# Stratum build helpers
#
# Current yiimp stratum builds with -march=x86-64-v2 (GCC 11+), links
# libsodium and randomx, and has legacy C code that GCC 14+ rejects by
# default. These helpers are shared by the single-server install, the
# remote stratum install and the stratum upgrade.
#########################################################

STRATUM_BUILD_LOG="${STRATUM_BUILD_LOG:-/var/log/yiimpool/stratum-build.log}"

# Run a build step, logging its output. Returns the command's status and
# prints the end of the log on failure (unlike hide_output, it never exits).
run_build_step() {
	local desc="$1" out rc pid
	shift
	out=$(mktemp)
	sudo mkdir -p "$(dirname "$STRATUM_BUILD_LOG")"
	"$@" >"$out" 2>&1 &
	pid=$!
	spinner
	wait "$pid"
	rc=$?
	{ echo "==> ${desc} (exit ${rc})"; cat "$out"; } | sudo tee -a "$STRATUM_BUILD_LOG" >/dev/null
	if [ "$rc" -ne 0 ]; then
		print_error "${desc} failed (full log: ${STRATUM_BUILD_LOG}). Last lines:"
		tail -n 30 "$out"
	fi
	rm -f "$out"
	return "$rc"
}

# Packages needed to compile stratum and blocknotify.
install_stratum_build_deps() {
	hide_output sudo apt-get install -y build-essential git cmake autoconf automake libtool pkg-config \
		libgmp-dev libcurl4-openssl-dev libssl-dev libsodium-dev libboost-dev zlib1g-dev
	# mysql_config comes from libmariadb-dev-compat (Debian/Ubuntu) or libmysqlclient-dev (Ubuntu).
	if ! command -v mysql_config >/dev/null 2>&1; then
		hide_output sudo apt-get install -y libmariadb-dev libmariadb-dev-compat
	fi
}

# Pick the newest versioned GCC >= 11 and export STRATUM_CC / STRATUM_CXX.
# The global gcc alternative is left alone: DaemonBuilder coin builds may rely on it.
select_stratum_compiler() {
	local v best=""
	_scan_gcc() {
		best=""
		for v in $(ls /usr/bin/gcc-[0-9]* 2>/dev/null | sed -n 's#^/usr/bin/gcc-\([0-9][0-9]*\)$#\1#p' | sort -n); do
			if [ "$v" -ge 11 ] && [ -x "/usr/bin/g++-$v" ]; then
				best="$v"
			fi
		done
	}
	_scan_gcc
	if [ -z "$best" ]; then
		hide_output sudo apt-get install -y gcc g++
		_scan_gcc
	fi
	if [ -z "$best" ]; then
		print_error "GCC 11 or newer is required to build stratum, and none could be installed."
		return 1
	fi
	STRATUM_CC="gcc-${best} -std=gnu17"
	if [ "$best" -ge 14 ]; then
		# GCC 14 turned implicit declarations and int/pointer mismatches into errors.
		STRATUM_CC="${STRATUM_CC} -fpermissive"
	fi
	STRATUM_CXX="g++-${best}"
	export STRATUM_CC STRATUM_CXX
	print_info "Building stratum with GCC ${best}"
	return 0
}

# build_stratum <yiimp stratum source dir>
# Leaves the binary at <dir>/stratum. Returns non-zero on failure.
build_stratum() {
	local dir="$1"
	local jobs
	jobs=$(nproc)

	if ! cd "$dir"; then
		print_error "Stratum source directory not found: $dir"
		return 1
	fi
	select_stratum_compiler || return 1

	run_build_step "Fetching stratum submodules" sudo git submodule update --init --recursive || return 1

	# Newer yiimp links randomx/librandomx.a but its GNUmakefile has no rule to build it.
	if [ -d randomx ] && [ -f randomx/CMakeLists.txt ] && [ ! -f randomx/librandomx.a ]; then
		sudo mkdir -p randomx/build
		run_build_step "Configuring randomx" sudo cmake -S randomx -B randomx/build -DCMAKE_BUILD_TYPE=Release -DARCH=native \
			-DCMAKE_C_COMPILER="${STRATUM_CXX/g++/gcc}" -DCMAKE_CXX_COMPILER="${STRATUM_CXX}" \
			-DCMAKE_CXX_FLAGS="-include cstdint" || return 1
		run_build_step "Building randomx" sudo make -C randomx/build -j"$jobs" || return 1
		sudo cp randomx/build/librandomx.a randomx/librandomx.a
	fi

	# "buildonly" exists in both the new GNUmakefile and the legacy Makefile.
	run_build_step "Compiling stratum" sudo make -j"$jobs" buildonly CC="$STRATUM_CC" CXX="$STRATUM_CXX" || return 1

	if [ ! -x "$dir/stratum" ]; then
		print_error "Stratum build finished but $dir/stratum was not produced."
		return 1
	fi
	print_success "Stratum compiled"
	return 0
}

#########################################################
# YiiMP database migrations
#
# Every sql/*.sql file in the yiimp checkout is applied once, in file-name
# (date) order, and recorded in the yiimpool_migrations table, so upgrades
# pick up new algos and tables without re-running old files.
#########################################################

# Migrations imported by Yiimpool v2.7.x and earlier, before tracking existed.
YIIMPOOL_LEGACY_SQL=(
	2024-03-18-add_aurum_algo.sql 2024-03-29-add_github_version.sql 2024-03-31-add_payout_threshold.sql
	2024-04-01-add_auto_exchange.sql 2024-04-01-shares_blocknumber.sql 2024-04-05-algos_port_color.sql
	2024-04-22-add_equihash_algos.sql 2024-04-23-add_pers_string.sql 2024-04-29-add_sellthreshold.sql
	2024-05-04-add_neoscrypt_xaya_algo.sql 2025-02-06-add_usemweb.sql 2025-02-13-add_xelisv2-pepew.sql
	2025-02-23-add_algo_kawpow.sql 2025-03-31-rename_table_exchange.sql 2025-10-05-add_argon2d1000.sql
	2025-10-07-add_yespowerADVC.sql 2025-10-27-add_flex.sql 2025-10-27-add_rinhash.sql
	2025-10-28-add_algo_phihash.sql 2025-11-19-add_algo_meowpow.sql 2025-12-16-add_algo_soterg.sql
	2026-03-29-add_algo_hoohash_pepew.sql
)

# apply_yiimp_migrations <sql dir> <database> <root password> [fresh|upgrade]
apply_yiimp_migrations() {
	local sql_dir="$1" db="$2" rootpw="$3" mode="${4:-fresh}"
	local f name applied=0 tracked
	local -a db_cmd=(sudo mariadb -u root -p"${rootpw}" "$db")

	"${db_cmd[@]}" -e "CREATE TABLE IF NOT EXISTS yiimpool_migrations (
		name VARCHAR(255) NOT NULL PRIMARY KEY,
		applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP)" || return 1

	tracked=$("${db_cmd[@]}" -N -e "SELECT COUNT(*) FROM yiimpool_migrations")
	if [ "$mode" = "upgrade" ] && [ "${tracked:-0}" -eq 0 ]; then
		# Pool installed before tracking: mark what older installers already imported.
		for name in "${YIIMPOOL_LEGACY_SQL[@]}"; do
			"${db_cmd[@]}" -e "INSERT IGNORE INTO yiimpool_migrations (name) VALUES ('${name}')"
		done
	fi

	for f in "$sql_dir"/*.sql; do
		[ -f "$f" ] || continue
		name=$(basename "$f")
		if [ -n "$("${db_cmd[@]}" -N -e "SELECT 1 FROM yiimpool_migrations WHERE name='${name}'")" ]; then
			continue
		fi
		print_status "Applying ${name}"
		# --force: some upstream files touch Yii2-only tables (e.g. `migration`) that the
		# legacy web app does not use; the rest of the file still has to apply.
		"${db_cmd[@]}" --force < "$f" >/dev/null 2>&1
		"${db_cmd[@]}" -e "INSERT IGNORE INTO yiimpool_migrations (name) VALUES ('${name}')"
		applied=$((applied + 1))
	done
	print_success "Database migrations up to date (${applied} applied)"
	return 0
}

#########################################################
# Install progress: "Step 3 of 10" banner with a bar and elapsed time
#########################################################

_repeat_char() { local i out=""; for ((i = 0; i < $2; i++)); do out+="$1"; done; printf '%s' "$out"; }

# install_stage <n> <total> <title>
install_stage() {
	local n="$1" total="$2" title="$3" width=24 fill elapsed
	[ -z "${YIIMPOOL_INSTALL_START:-}" ] && YIIMPOOL_INSTALL_START=$(date +%s) && export YIIMPOOL_INSTALL_START
	elapsed=$(( $(date +%s) - YIIMPOOL_INSTALL_START ))
	fill=$(( n * width / total ))
	printf '\n\033[1;36m  Step %d of %d\033[0m  \033[0;36m%s\033[2m%s\033[0m  \033[2m%02d:%02d elapsed\033[0m\n' \
		"$n" "$total" "$(_repeat_char █ "$fill")" "$(_repeat_char ░ $(( width - fill )))" \
		$(( elapsed / 60 )) $(( elapsed % 60 ))
	print_header "$title"
	if [ -n "${STORAGE_ROOT:-}" ] && [ -w "$STORAGE_ROOT/yiimp/yiimp_setup/log" ] 2>/dev/null; then
		echo "$(date '+%F %T') step ${n}/${total}: ${title}" >> "$STORAGE_ROOT/yiimp/yiimp_setup/log/installer.log"
	fi
}

#########################################################
# Menus (dialog) look and update status
#########################################################

# Dark dialog theme and a top bar with version, OS and host for every menu.
yiimpool_ui_init() {
	local os ver
	if [ -r /etc/yiimpool/dialogrc ]; then
		export DIALOGRC=/etc/yiimpool/dialogrc
	elif [ -r "$HOME/Yiimpoolv1/install/dialogrc" ]; then
		export DIALOGRC="$HOME/Yiimpoolv1/install/dialogrc"
	fi
	export NCURSES_NO_UTF8_ACS=1
	os=$(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-Linux}")
	ver="${VERSION:-}"
	YIIMPOOL_BACKTITLE="YiimPool ${ver}  ·  ${os}  ·  $(hostname -f 2>/dev/null || hostname)"
	export YIIMPOOL_BACKTITLE
}

# Prints the newest published YiimPool release tag (empty if GitHub is unreachable).
# Cached for an hour so menus open instantly.
yiimpool_latest_release() {
	local cache="/tmp/.yiimpool-latest-release"
	if [ -f "$cache" ] && [ -n "$(find "$cache" -mmin -60 2>/dev/null)" ]; then
		cat "$cache"
		return
	fi
	curl -fsS --max-time 4 https://api.github.com/repos/afiniel/Yiimpoolv1/releases/latest 2>/dev/null \
		| sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n1 | tee "$cache" 2>/dev/null
}

# True when tag $1 is newer than tag $2 (version-aware: v2.10.0 > v2.9.9).
version_newer() {
	[ -n "$1" ] && [ -n "$2" ] && [ "$1" != "$2" ] && \
		[ "$(printf '%s\n%s\n' "${1#v}" "${2#v}" | sort -V | tail -n1)" = "${1#v}" ]
}

# One line for menus: "update available" or "up to date" (dialog --colors markup).
yiimpool_update_line() {
	local latest
	latest=$(yiimpool_latest_release)
	if version_newer "$latest" "${VERSION:-}"; then
		echo "\\Z3●\\Zn Update available: \\Zb${latest}\\Zn (Manage and upgrade → Upgrade YiimPool)"
	elif [ -n "$latest" ]; then
		echo "\\Z2●\\Zn YiimPool is up to date"
	else
		echo "\\Z7●\\Zn Could not check for updates"
	fi
}

BOLD='\033[1m'
DIM='\033[2m'

# ── Title ──────────────────────── (cyan bold, fills terminal width)
print_header() {
    local title="$1"
    local width
    width=$(tput cols 2>/dev/null || echo 60)
    local prefix="── ${title} "
    # ${#prefix} counts visual characters correctly in a UTF-8 locale;
    # subtract 4 for the two '─' chars in the prefix (each is 1 visual col
    # but bash counts them as 1 char each — no adjustment needed on modern bash).
    # Use printf "%.0s─" to repeat the box-drawing char without tr byte issues.
    local remaining=$(( width - ${#prefix} ))
    [ "$remaining" -lt 2 ] && remaining=2
    local fill
    fill=$(printf "%.0s─" $(seq 1 "$remaining"))
    echo -e "\n\033[1;36m${prefix}${fill}${NC}\n"
}

#   →  message  (cyan arrow)
print_status() {
    echo -e "  \033[0;36m→${NC}  $1"
}

#   ✔  message  (green tick)
print_success() {
    echo -e "  ${GREEN}✔${NC}  $1"
}

#   ✖  message  (red bold)
print_error() {
    echo -e "  ${RED}${BOLD}✖${NC}  ${BOLD}$1${NC}"
}

#   ⚠  message  (yellow)
print_warning() {
    echo -e "  ${YELLOW}⚠${NC}  $1"
}

#   ·  message  (dim)
print_info() {
    echo -e "  ${DIM}·${NC}  $1"
}

# full-width thin divider line (dim)
print_divider() {
    local width
    width=$(tput cols 2>/dev/null || echo 60)
    local fill
    fill=$(printf "%.0s─" $(seq 1 "$width"))
    echo -e "\n${DIM}${fill}${NC}\n"
}