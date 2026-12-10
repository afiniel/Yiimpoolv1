#!/usr/bin/env bash

##################################################################################
# This is the entry point for configuring the system.                            #
# Source https://mailinabox.email/ https://github.com/mail-in-a-box/mailinabox   #
# Updated by Afiniel for yiimpool use...                                         #
##################################################################################

source /etc/functions.sh
source /etc/yiimpool.conf

set -eu -o pipefail

function on_install_error {
	read line file <<<$(caller)
	echo "An error occurred in line $line of file $file:" >&2
	sed "${line}q;d" "$file" >&2
}
trap on_install_error ERR
term_art
echo
echo -e "$YELLOW Install DaemonBuilder Requirements${NC}"
echo

cd $HOME/Yiimpoolv1/daemon_builder || exit 1
source start.sh

set +eu +o pipefail
cd $HOME/Yiimpoolv1/yiimp_single || exit 1