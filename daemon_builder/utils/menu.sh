#!/usr/bin/env bash

#
# This is the main menu For Daemon Builder
#
# Author: Afiniel
#
# Updated: 2026-03-28
#

source /etc/daemonbuilder.sh
source "$STORAGE_ROOT/daemon_builder/conf/info.sh"

cd "$STORAGE_ROOT/daemon_builder" || exit

yiimpool_ui_init

# Updates go through the YiimPool upgrade (checks out a release tag);
# a plain "git pull" fails on the tag checkout the installer uses.
LATESTVER=$(yiimpool_latest_release)
if version_newer "${LATESTVER}" "${VERSION}"; then
    if dialog --colors --backtitle "$YIIMPOOL_BACKTITLE" --title " Update available " \
        --yesno "YiimPool \Zb${LATESTVER}\Zn is available (installed: ${VERSION}).\n\nUpgrade now? DaemonBuilder is updated as part of it." 9 64; then
        clear
        cd "$HOME/Yiimpoolv1/yiimp_upgrade" || exit 1
        source upgrade.sh
        exit 0
    fi
fi

RESULT=$(dialog --stdout --colors --backtitle "$YIIMPOOL_BACKTITLE" --title " DaemonBuilder ${VERSION} " \
    --cancel-label "Exit" --menu "Build coin daemons for your pool.\n\n\Zb\Z6Wallets\Zn  ${STORAGE_ROOT}/wallets" 14 70 3 \
    1 "Build a new coin daemon" \
    2 "Update an existing coin daemon" \
    3 "Exit DaemonBuilder")

case "$RESULT" in
    1)
        clear
        cd "$STORAGE_ROOT/daemon_builder"
        source menu1.sh
        ;;
    2)
        clear
        cd "$STORAGE_ROOT/daemon_builder"
        source menu2.sh
        ;;
    *)
        clear
        echo -e "$CYAN ------------------------------------------------------------------------------- $NC"
        echo -e "$YELLOW You have chosen to exit the Daemon Builder.$NC"
        echo -e "$YELLOW Type: $BLUE daemonbuilder $YELLOW anytime to start the menu again.$NC"
        echo -e "$CYAN ------------------------------------------------------------------------------- $NC"
        exit;
        ;;
esac