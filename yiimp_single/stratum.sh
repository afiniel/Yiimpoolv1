#!/usr/bin/env bash

##########################################
# Created by Afiniel for Yiimpool use
# 
# This script compiles and sets up the 
# Stratum server for a YiiMP cryptocurrency 
# mining pool. It builds necessary components 
# such as blocknotify, iniparser, and stratum, 
# sets up the file structure, and updates 
# configuration files with appropriate 
# database and server information.
# 
# Author: Afiniel
# Date: 2024-07-15
##########################################

# Load configuration files
source /etc/functions.sh
source /etc/yiimpool.conf
source "$STORAGE_ROOT/yiimp/.yiimp.conf"
source "$HOME/Yiimpoolv1/yiimp_single/.wireguard.install.cnf"


term_art

# Navigate to the setup directory
cd "$STORAGE_ROOT/yiimp/yiimp_setup" || exit 1

print_header "Build Dependencies"
print_status "Installing packages needed to compile stratum"
hide_output sudo apt-get update
install_stratum_build_deps
print_success "Build dependencies installed"

print_header "Compiling blocknotify"
cd "$STORAGE_ROOT/yiimp/yiimp_setup/yiimp/blocknotify" || exit 1
sudo sed -i "s/tu8tu5/$BlocknotifyPassword/" blocknotify.cpp
hide_output sudo make -j"$(nproc)"

print_header "Compiling stratum"
print_info "This can take several minutes. Build log: ${STRATUM_BUILD_LOG}"
if ! build_stratum "$STORAGE_ROOT/yiimp/yiimp_setup/yiimp/stratum"; then
    print_error "Stratum build failed. The pool cannot run without it."
    exit 1
fi

print_header "File Structure Setup"
print_status "Creating stratum directory structure"
cd "$STORAGE_ROOT/yiimp/yiimp_setup/yiimp/stratum" || exit 1
sudo cp -a config.sample/. "$STORAGE_ROOT/yiimp/site/stratum/config"
sudo cp -r stratum run.sh "$STORAGE_ROOT/yiimp/site/stratum"

cd "$STORAGE_ROOT/yiimp/yiimp_setup/yiimp" || exit 1
sudo cp blocknotify/blocknotify $STORAGE_ROOT/yiimp/site/stratum
sudo cp blocknotify/blocknotify /usr/bin

print_status "Creating stratum run scripts"
# Create run.sh for stratum config
sudo tee "$STORAGE_ROOT/yiimp/site/stratum/config/run.sh" > /dev/null <<'EOF'
#!/usr/bin/env bash
source /etc/yiimpool.conf
source $STORAGE_ROOT/yiimp/.yiimp.conf
ulimit -n 10240
ulimit -u 10240
cd "$STORAGE_ROOT/yiimp/site/stratum" || exit 1
while true; do
  ./stratum config/$1
  sleep 2
done
exec bash
EOF

sudo chmod +x "$STORAGE_ROOT/yiimp/site/stratum/config/run.sh"

sudo tee "$STORAGE_ROOT/yiimp/site/stratum/run.sh" > /dev/null <<'EOF'
#!/usr/bin/env bash
source /etc/yiimpool.conf
source $STORAGE_ROOT/yiimp/.yiimp.conf
cd "$STORAGE_ROOT/yiimp/site/stratum/config/" && ./run.sh $*
EOF

sudo chmod +x "$STORAGE_ROOT/yiimp/site/stratum/run.sh"

print_header "Stratum Database Configuration"
print_status "Updating stratum configuration with database credentials"
cd "$STORAGE_ROOT/yiimp/site/stratum/config" || exit 1
sudo sed -i "s/password = tu8tu5/password = $BlocknotifyPassword/g" *.conf
sudo sed -i "s/server = yaamp.com/server = $StratumURL/g" *.conf
if [[ ("$wireguard" == "true") ]]; then
    print_info "Configuring for WireGuard: Using internal IP ${DBInternalIP}"
    sudo sed -i "s/host = yaampdb/host = $DBInternalIP/g" *.conf
else
    print_info "Configuring for local setup: Using localhost"
    sudo sed -i "s/host = yaampdb/host = localhost/g" *.conf
fi
sudo sed -i "s/database = yaamp/database = $YiiMPDBName/g" *.conf
sudo sed -i "s/username = root/username = $StratumDBUser/g" *.conf
sudo sed -i "s/password = patofpaq/password = $StratumUserDBPassword/g" *.conf

print_status "Setting directory permissions"
sudo setfacl -m u:"$USER":rwx "$STORAGE_ROOT/yiimp/site/stratum/"
sudo setfacl -m u:"$USER":rwx "$STORAGE_ROOT/yiimp/site/stratum/config"

print_header "Installation Summary"
print_success "Stratum server build completed successfully"
print_info "Stratum URL: $StratumURL"
print_info "Installation Directory: $STORAGE_ROOT/yiimp/site/stratum"
print_info "Configuration Directory: $STORAGE_ROOT/yiimp/site/stratum/config"
print_info "Blocknotify Location: /usr/bin/blocknotify"

print_divider

#hide_output sudo update-alternatives --set gcc /usr/bin/gcc-10
#hide_output sudo update-alternatives --set g++ /usr/bin/g++-10
cd "$HOME/Yiimpoolv1/yiimp_single" || exit 1