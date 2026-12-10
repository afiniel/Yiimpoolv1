#!/usr/bin/env bash

#####################################################
# Created by Afiniel for Yiimpool use
#
# This script contains utility functions for the upgrade process
#
# Author: Afiniel
# Date: 2026-03-06
#####################################################

YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[1;34m'
NC='\033[0m'

STORAGE_ROOT="${STORAGE_ROOT:-/home/crypto-data}"
SITE_DIR="$STORAGE_ROOT/yiimp/site"
STRATUM_DIR="$SITE_DIR/stratum"
STRATUM_CONF="$STRATUM_DIR/config"
BACKUP_DIR="$HOME/yiimpool_backups"

# Query the GitHub API and return the latest YiimPool release tag.
# Returns the tag string on success, exits non-zero on failure.
# Does not require jq — uses grep/sed as primary parser with jq as optional enhancement.
get_latest_release() {
    local repo="afiniel/Yiimpoolv1"
    local response latest

    response=$(curl -sL --max-time 15 \
        "https://api.github.com/repos/${repo}/releases/latest" 2>/dev/null)

    if [ -z "$response" ]; then
        log_message "$RED" "No response from GitHub API. Check your internet connection."
        return 1
    fi

    # Parse tag_name: use jq if available, otherwise grep+sed (no extra deps needed)
    if command -v jq &>/dev/null; then
        latest=$(printf '%s' "$response" | jq -r '.tag_name' 2>/dev/null)
    else
        latest=$(printf '%s' "$response" \
            | grep -o '"tag_name"[[:space:]]*:[[:space:]]*"[^"]*"' \
            | head -1 \
            | sed 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/')
    fi

    if [ -z "$latest" ] || [ "$latest" = "null" ]; then
        log_message "$RED" "Could not parse release tag from GitHub API response."
        return 1
    fi

    echo "$latest"
}

log_message() {
    local level=$1
    local message=$2
    echo -e "${level}[$(date '+%Y-%m-%d %H:%M:%S')] ${message}${NC}"
}

check_services() {
    local services=("nginx" "mysql" "php${PHP_VERSION}-fpm")
    local all_running=true
    
    for service in "${services[@]}"; do
        if ! systemctl is-active --quiet "$service"; then
            log_message "$RED" "Service $service is not running"
            all_running=false
        fi
    done
    
    if [ "$all_running" = true ]; then
        log_message "$GREEN" "All required services are running"
        return 0
    else
        return 1
    fi
}

verify_requirements() {
    log_message "$YELLOW" "Verifying system requirements..."
    
    local free_space=$(df -m / | awk 'NR==2 {print $4}')
    if [ "$free_space" -lt 5000 ]; then
        log_message "$RED" "Not enough disk space. At least 5GB required."
        return 1
    fi
    
    local free_mem=$(free -m | awk 'NR==2 {print $4}')
    if [ "$free_mem" -lt 1024 ]; then
        log_message "$RED" "Not enough free memory. At least 1GB required."
        return 1
    fi
    
    if ! check_services; then
        return 1
    fi
    
    log_message "$GREEN" "System requirements verified"
    return 0
}

backup_system() {
    log_message "$YELLOW" "Creating system backup..."
    
    local backup_name="yiimpool_backup_$(date +%Y%m%d_%H%M%S)"
    local backup_path="$BACKUP_DIR/$backup_name"
    
    sudo mkdir -p "$backup_path"
    sudo cp -r /etc/yiimpool* "$backup_path/"
    
    if [ -d "$SITE_DIR" ]; then
        sudo cp -r "$SITE_DIR/configuration" "$backup_path/site_config"
        sudo cp -r "$SITE_DIR/stratum/config" "$backup_path/stratum_config"
    fi
    
    if command -v mysqldump &>/dev/null; then
        if [ -f "/root/.my.cnf" ]; then
            sudo mysqldump --defaults-file=/root/.my.cnf --all-databases > "$backup_path/database_backup.sql"
        fi
    fi
    
    cd "$BACKUP_DIR"
    sudo tar -czf "${backup_name}.tar.gz" "$backup_name"
    sudo rm -rf "$backup_name"
    
    log_message "$GREEN" "Backup completed: ${backup_name}.tar.gz"
}

upgrade_stratum() {
    log_message "$YELLOW" "Upgrading stratum..."
    
    if [ -f "$STORAGE_ROOT/yiimp/.yiimp.conf" ]; then
        source $STORAGE_ROOT/yiimp/.yiimp.conf
    else
        log_message "$RED" "YiiMP configuration file not found. Exiting..."
        return 1
    fi
    
    if [ -z "$YiiMPRepo" ]; then
        log_message "$RED" "YiiMP repository URL not found in configuration. Exiting..."
        return 1
    fi
    
    YIIMP_DIR="$STORAGE_ROOT/yiimp/yiimp_setup/yiimp"
    
    if [ -d "$STRATUM_CONF" ]; then
        log_message "$GREEN" "Backing up stratum configuration..."
        BACKUP_TIMESTAMP=$(date +%Y%m%d_%H%M%S)
        sudo cp -r "$STRATUM_CONF" "${STRATUM_CONF}_backup_${BACKUP_TIMESTAMP}"
        
        if [ -f "$STRATUM_CONF/stratum.conf" ]; then
            sudo cp "$STRATUM_CONF/stratum.conf" "${STRATUM_CONF}/stratum.conf.backup_${BACKUP_TIMESTAMP}"
        fi
    else
        log_message "$RED" "Stratum configuration directory not found at $STRATUM_CONF"
        return 1
    fi
    
    if [[ -d "$YIIMP_DIR" ]]; then
        sudo rm -rf "$YIIMP_DIR"
    fi
    
    log_message "$GREEN" "Cloning fresh YiiMP repository from $YiiMPRepo..."
    if ! sudo git clone "${YiiMPRepo}" "$YIIMP_DIR"; then
        log_message "$RED" "Failed to clone YiiMP repository. Exiting..."
        return 1
    fi
    
    log_message "$GREEN" "Building stratum components..."
    install_stratum_build_deps
    if ! build_stratum "$YIIMP_DIR/stratum"; then
        log_message "$RED" "Failed to build stratum. See ${STRATUM_BUILD_LOG} for the full build output."
        return 1
    fi
    log_message "$GREEN" "stratum built successfully!"
    
    log_message "$GREEN" "Installing stratum..."
    if ! sudo mv stratum "$STRATUM_DIR/"; then
        log_message "$RED" "Failed to install stratum."
        return 1
    fi
    
    sudo chown www-data:www-data "$STRATUM_DIR/stratum"
    sudo chmod 750 "$STRATUM_DIR/stratum"
    
    sudo mkdir -p "$STRATUM_CONF"
    
    log_message "$GREEN" "Restoring stratum configuration..."
    LATEST_BACKUP=$(ls -td "${STRATUM_CONF}_backup_"* | head -1)
    if [ -d "$LATEST_BACKUP" ]; then
        sudo cp -r "$LATEST_BACKUP/"* "$STRATUM_CONF/"
        sudo chown -R www-data:www-data "$STRATUM_CONF"
        sudo chmod -R 750 "$STRATUM_CONF"
        log_message "$GREEN" "Stratum configuration restored from $LATEST_BACKUP"
    else
        log_message "$YELLOW" "No backup found — applying credentials to fresh config.sample files..."
    fi

    log_message "$YELLOW" "Applying pool credentials to stratum config files..."
    UPDATE_CONF_SCRIPT="$HOME/Yiimpoolv1/yiimp_upgrade/utils/update_stratum_conf.sh"
    if [ -f "$UPDATE_CONF_SCRIPT" ]; then
        if ! bash "$UPDATE_CONF_SCRIPT"; then
            log_message "$RED" "Failed to update stratum config credentials."
            return 1
        fi
    else
        log_message "$RED" "update_stratum_conf.sh not found at $UPDATE_CONF_SCRIPT"
        return 1
    fi

    sudo cp "$YIIMP_DIR/web/yaamp/core/functions/yaamp.php" "$SITE_DIR/web/yaamp/core/functions/"

    # New stratum builds can add algos: bring the database up to date on the
    # server that hosts it (a remote stratum server has no local database).
    if [ -n "${DBRootPassword:-}" ] && [ -n "${YiiMPDBName:-}" ] && systemctl is-active --quiet mariadb 2>/dev/null; then
        log_message "$YELLOW" "Applying new YiiMP database migrations..."
        apply_yiimp_migrations "$YIIMP_DIR/sql" "$YiiMPDBName" "$DBRootPassword" upgrade || \
            log_message "$RED" "Some database migrations failed; check MariaDB logs."
    fi

    log_message "$GREEN" "Stratum upgrade completed successfully!"
    return 0
}

verify_upgrade() {
    log_message "$YELLOW" "Verifying upgrade..."
    
    if ! check_services; then
        log_message "$RED" "Service check failed after upgrade"
        return 1
    fi
    
    log_message "$GREEN" "Upgrade verification completed successfully"
    return 0
}

restore_from_backup() {
    local backup_file=$1
    
    if [ ! -f "$backup_file" ]; then
        log_message "$RED" "Backup file not found: $backup_file"
        return 1
    fi
    
    log_message "$YELLOW" "Restoring from backup: $backup_file"
    
    sudo systemctl stop nginx php${PHP_VERSION}-fpm
    
    cd "$BACKUP_DIR"
    sudo tar -xzf "$backup_file"
    
    local backup_dir="${backup_file%.tar.gz}"
    
    sudo cp -r "$backup_dir/yiimpool"* /etc/
    
    if [ -d "$backup_dir/site_config" ]; then
        sudo cp -r "$backup_dir/site_config"/* "$SITE_DIR/configuration/"
    fi
    
    if [ -d "$backup_dir/stratum_config" ]; then
        sudo cp -r "$backup_dir/stratum_config"/* "$SITE_DIR/stratum/config/"
    fi
    
    sudo rm -rf "$backup_dir"
    
    sudo systemctl start nginx php${PHP_VERSION}-fpm
    
    log_message "$GREEN" "Restore completed"
    return 0
} 