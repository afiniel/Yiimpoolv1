#!/usr/bin/env bash

#####################################################
# Created by Afiniel for Yiimpool use...
#####################################################

# Source necessary configuration files
source /etc/functions.sh
source /etc/yiimpool.conf

print_header "MOTD Configuration Setup"

print_status "Installing required MOTD packages"
# The YiimPool MOTD is self-contained: no landscape-common/update-notifier,
# which Debian does not ship. figlet/lolcat only colour the banner.
apt_install_available figlet lolcat

print_status "Installing the YiimPool MOTD (${DISTRO_NAME:-$DISTRO})"
if is_debian; then
    MOTD_SRC="$HOME/Yiimpoolv1/yiimp_single/debian/etc/update-motd.d"
else
    MOTD_SRC="$HOME/Yiimpoolv1/yiimp_single/ubuntu/etc/update-motd.d"
fi
OUR_SNIPPETS="00-header 10-sysinfo 90-footer"
sudo mkdir -p /etc/update-motd.d /etc/update-motd.d.disabled
# Disable the distribution's snippets so only ours is shown (kept, not deleted)
for f in /etc/update-motd.d/*; do
    [ -e "$f" ] || continue
    base=$(basename "$f")
    case " $OUR_SNIPPETS " in
        *" $base "*) ;;
        *) sudo mv -f "$f" "/etc/update-motd.d.disabled/$base" 2>/dev/null || true ;;
    esac
done
for f in $OUR_SNIPPETS; do
    sudo install -m 755 "$MOTD_SRC/$f" "/etc/update-motd.d/$f"
done
# pam_motd also prints the static /etc/motd (older YiimPool versions wrote the MOTD there); empty it so text is not shown twice
if [ -s /etc/motd ]; then
    sudo cp /etc/motd /etc/motd.yiimpool-backup
    sudo truncate -s 0 /etc/motd
fi
print_success "MOTD installed"

print_status "Installing system management scripts"
sudo cp -r $HOME/Yiimpoolv1/yiimp_single/ubuntu/screens /usr/bin/
sudo chmod +x /usr/bin/screens
sudo cp -r $HOME/Yiimpoolv1/yiimp_single/ubuntu/stratum /usr/bin/
sudo chmod +x /usr/bin/stratum


printf '%s\n' '#!/usr/bin/env bash' 'clear' 'run-parts /etc/update-motd.d/' | sudo tee /usr/bin/motd >/dev/null
sudo chmod +x /usr/bin/motd

print_success "MOTD setup completed successfully"

cd $HOME/Yiimpoolv1/yiimp_single || exit 1