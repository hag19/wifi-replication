#!/bin/bash

# ROGUE AP - ARCH LINUX SETUP

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}"
echo "╔════════════════════════════════════════════════════════════╗"
echo "║           ROGUE AP - ARCH LINUX SETUP                      ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}[!] Run as root: sudo ./setup.sh${NC}"
    exit 1
fi

echo -e "${YELLOW}[*] Installing packages...${NC}"
pacman -S --needed --noconfirm \
    hostapd \
    dnsmasq \
    nginx \
    php-fpm \
    iptables \
    iw \
    wireless_tools \
    net-tools \
    aircrack-ng \
    python \
    python-pip \
    iproute2 \
    tcpdump \
    ettercap \
    wireshark-cli

echo -e "${YELLOW}[*] Installing Python dependencies...${NC}"
pip install --break-system-packages scapy netfilterqueue 2>/dev/null || pip install scapy netfilterqueue

echo -e "${YELLOW}[*] Enabling PHP extensions...${NC}"
sed -i 's/;extension=sqlite3/extension=sqlite3/' /etc/php/php.ini 2>/dev/null
sed -i 's/;extension=pdo_sqlite/extension=pdo_sqlite/' /etc/php/php.ini 2>/dev/null

echo -e "${YELLOW}[*] Creating directories...${NC}"
mkdir -p /var/www/portal /var/log/rogue_ap
chmod 777 /var/log/rogue_ap

# Portal files are optional (not required by course)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -d "$SCRIPT_DIR/portal" ]; then
    echo -e "${YELLOW}[*] Copying portal files...${NC}"
    cp -r "$SCRIPT_DIR/portal/"* /var/www/portal/
    chmod -R 755 /var/www/portal
fi

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                 SETUP COMPLETE!                            ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""

# List available WiFi interfaces
echo -e "${CYAN}Available WiFi interfaces:${NC}"
echo -e "${YELLOW}─────────────────────────────────────────────────────────────${NC}"
WIFI_FOUND=0
for iface in $(iw dev 2>/dev/null | grep Interface | awk '{print $2}'); do
    WIFI_FOUND=1
    # Get driver info
    DRIVER=$(readlink /sys/class/net/$iface/device/driver 2>/dev/null | xargs basename 2>/dev/null || echo "unknown")
    PHY=$(iw dev $iface info 2>/dev/null | grep wiphy | awk '{print "phy"$2}')
    MAC=$(cat /sys/class/net/$iface/address 2>/dev/null || echo "unknown")
    
    # Check if supports AP mode
    AP_SUPPORT="No"
    if iw phy $PHY info 2>/dev/null | grep -q "* AP"; then
        AP_SUPPORT="${GREEN}Yes${NC}"
    else
        AP_SUPPORT="${RED}No${NC}"
    fi
    
    echo -e "  ${GREEN}$iface${NC}"
    echo -e "    Driver:   $DRIVER"
    echo -e "    MAC:      $MAC"
    echo -e "    AP Mode:  $AP_SUPPORT"
    echo ""
done

if [ $WIFI_FOUND -eq 0 ]; then
    echo -e "  ${RED}No WiFi interfaces found!${NC}"
    echo -e "  ${YELLOW}Please connect a USB WiFi adapter${NC}"
    echo ""
fi

# List network interfaces for Internet
echo -e "${CYAN}Available Internet interfaces (for NAT):${NC}"
echo -e "${YELLOW}─────────────────────────────────────────────────────────────${NC}"
for iface in $(ip link show | grep -E "^[0-9]+" | awk -F: '{print $2}' | tr -d ' ' | grep -v lo); do
    # Skip WiFi interfaces
    if iw dev $iface info 2>/dev/null | grep -q Interface; then
        continue
    fi
    # Check if has IP
    IP=$(ip addr show $iface 2>/dev/null | grep "inet " | awk '{print $2}' | head -1)
    if [ -n "$IP" ]; then
        echo -e "  ${GREEN}$iface${NC} - $IP"
    fi
done
echo ""

echo -e "${YELLOW}─────────────────────────────────────────────────────────────${NC}"
echo -e "${CYAN}Usage:${NC}"
echo "  sudo ./run.sh <wifi_iface> <ssid> <channel> <internet_iface> [ettercap]"
echo ""
echo -e "${CYAN}Examples:${NC}"
echo "  sudo ./run.sh wlan1 'Free_WiFi' 6 enp6s0"
echo "  sudo ./run.sh wlan1 'Airport_Free' 6 enp6s0 ettercap"
echo ""
echo -e "${CYAN}Packet modification (run in separate terminal):${NC}"
echo "  sudo python3 nfqueue_modifier.py"
echo ""
echo -e "${CYAN}View captures:${NC}"
echo "  ls -la /var/log/rogue_ap/"
echo "  tcpdump -r /var/log/rogue_ap/capture_*.pcap"
echo ""
