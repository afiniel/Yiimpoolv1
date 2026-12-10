#!/usr/bin/env bash

#####################################################
# Created by Afiniel for Yiimpool use
#
# This is the main Options menu for YiimPool.
# Accessible via: yiimpool → Manage & Upgrade Options
#
# Author: Afiniel
# Updated: 2026-03-06
#####################################################

source /etc/yiimpooldonate.conf
source /etc/functions.sh
source /etc/yiimpoolversion.conf

yiimpool_ui_init

show_menu() {
    RESULT=$(dialog --stdout --colors --backtitle "$YIIMPOOL_BACKTITLE" \
        --title " Manage and upgrade " --cancel-label "Back" \
        --menu "$(yiimpool_update_line)\n\n\Zb\Z6Upgrade\Zn 1-2    \Zb\Z6Tools\Zn 3-7" 19 70 8 \
        1 "Upgrade YiimPool installer" \
        2 "Upgrade stratum only (rebuild + new algos)" \
        3 "Add a new stratum server" \
        4 "Restore from backup" \
        5 "System health check" \
        6 "View update history" \
        7 "Database tools" \
        8 "Exit")

    case "$RESULT" in
        1)
            clear
            cd "$HOME/Yiimpoolv1/install"
            source bootstrap_upgrade.sh
            exit 0
            ;;
        2)
            clear
            print_status "Starting stratum-only upgrade"
            cd "$HOME/Yiimpoolv1/yiimp_upgrade"
            source upgrade.sh --stratum-only
            exit 0
            ;;
        3)
            clear
            print_status "Starting add-stratum-server flow"
            cd "$HOME/Yiimpoolv1/install"
            source start_add_stratum.sh
            exit 0
            ;;
        4)
            clear
            print_status "Starting restore from backup"
            cd "$HOME/Yiimpoolv1/yiimp_upgrade/utils"
            source restore.sh
            exit 0
            ;;
        5)
            clear
            print_status "Running system health check..."
            cd "$HOME/Yiimpoolv1/yiimp_upgrade"
            source health_check.sh
            exit 0
            ;;
        6)
            clear
            print_status "Git history (last 30 days)"
            echo
            cd "$HOME/Yiimpoolv1"
            git log --pretty=format:"%C(yellow)%h%Creset  %s  %C(cyan)(%cr)%Creset  <%an>" \
                --since="30 days ago" \
                || print_warning "No git history available"
            echo
            print_info "Press Enter to return to this menu"
            read -r
            show_menu
            ;;
        7)
            clear
            print_status "Opening database tool menu"
            cd "$HOME/Yiimpoolv1/yiimp_upgrade"
            source dbtoolmenu.sh
            ;;
        8)
            clear
            motd
            print_success "Exited Manage & Upgrade menu"
            print_info "Run yiimpool anytime to open the main menu again"
            exit 0
            ;;
        *)
            # Back / Esc: return to the main menu
            clear
            cd "$HOME/Yiimpoolv1/install" && source menu.sh
            ;;
    esac
}

# Start the menu
show_menu
