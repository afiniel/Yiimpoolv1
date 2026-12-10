#!/usr/bin/env bash

#
# YiimPool main menu (the `yiimpool` command)
#
# Author: Afiniel
# Updated: 2026-12-10
#

# Load configuration and functions
source /etc/yiimpool.conf
source /etc/yiimpoolversion.conf
source /etc/functions.sh

yiimpool_ui_init

if [ -d "${STORAGE_ROOT:-/home/crypto-data}/yiimp/site/web" ]; then
    POOL_STATE="\Zb\Z6Pool\Zn    installed in ${STORAGE_ROOT}/yiimp/site"
    INSTALL_LABEL="Reinstall YiiMP pool"
else
    POOL_STATE="\Zb\Z6Pool\Zn    not installed yet"
    INSTALL_LABEL="Install YiiMP pool"
fi

RESULT=$(dialog --stdout --colors --nocancel --backtitle "$YIIMPOOL_BACKTITLE" \
    --title " YiimPool ${VERSION} " --default-item 1 \
    --menu "${POOL_STATE}\n$(yiimpool_update_line)\n\nWhat would you like to do?" 17 70 5 \
    1 "${INSTALL_LABEL}" \
    2 "Manage and upgrade" \
    3 "DaemonBuilder: build or update coin daemons" \
    4 "System health check" \
    5 "Exit")

case "$RESULT" in
    1)
        clear
        print_header "YiiMP pool install"
        print_status "Starting the WireGuard prompt and pool installer (this can take a long time)"
        cd "$HOME/Yiimpoolv1/yiimp_single" || exit 1
        source start.sh
        ;;
    2)
        clear
        cd "$HOME/Yiimpoolv1/install" || exit 1
        source options.sh
        ;;
    3)
        clear
        if command -v daemonbuilder >/dev/null 2>&1; then
            daemonbuilder
        else
            print_warning "DaemonBuilder is installed together with the pool. Install the pool first."
        fi
        ;;
    4)
        clear
        cd "$HOME/Yiimpoolv1/yiimp_upgrade" || exit 1
        source health_check.sh
        ;;
    *)
        clear
        motd
        print_info "Run yiimpool anytime to open this menu again"
        exit 0
        ;;
esac
