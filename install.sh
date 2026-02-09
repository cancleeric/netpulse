#!/bin/bash
# NetPulse Installer
set -euo pipefail

INSTALL_DIR="/opt/netpulse"
CONF_DIR="/etc/netpulse"
LOG_DIR="/var/log/netpulse"

echo "🫀 Installing NetPulse..."

# Check root
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: Please run as root (sudo ./install.sh)"
    exit 1
fi

# Check dependencies
MISSING=()
for cmd in nmcli iw arping dhclient; do
    command -v "$cmd" >/dev/null 2>&1 || MISSING+=("$cmd")
done
if [ ${#MISSING[@]} -gt 0 ]; then
    echo "Missing dependencies: ${MISSING[*]}"
    echo "Install with: apt install iw iputils-arping isc-dhcp-client network-manager"
    read -p "Install now? [y/N] " yn
    if [[ "$yn" =~ ^[yY] ]]; then
        apt-get update && apt-get install -y iw iputils-arping isc-dhcp-client network-manager
    else
        exit 1
    fi
fi

# Stop existing services
for svc in netpulse-guardian netpulse-watchdog netpulse-recovery netpulse-tuner; do
    systemctl stop "$svc" 2>/dev/null || true
done

# Install files
echo "Installing to $INSTALL_DIR..."
mkdir -p "$INSTALL_DIR"
cp -r bin lib "$INSTALL_DIR/"
chmod +x "$INSTALL_DIR/bin/"*

# Config
mkdir -p "$CONF_DIR"
if [ ! -f "$CONF_DIR/netpulse.conf" ]; then
    cp conf/netpulse.conf.example "$CONF_DIR/netpulse.conf"
    chmod 600 "$CONF_DIR/netpulse.conf"
    echo "  Created $CONF_DIR/netpulse.conf — please edit it!"
else
    echo "  Config exists, skipping (check .example for new options)"
fi

# Log dir
mkdir -p "$LOG_DIR"

# Systemd services
echo "Installing systemd services..."
cp systemd/*.service /etc/systemd/system/
systemctl daemon-reload

# Enable & start
for svc in netpulse-tuner netpulse-guardian netpulse-watchdog netpulse-recovery; do
    systemctl enable "$svc"
    systemctl start "$svc"
    echo "  ✅ $svc"
done

# Status link
ln -sf "$INSTALL_DIR/bin/netpulse-status" /usr/local/bin/netpulse-status

echo ""
echo "🫀 NetPulse installed!"
echo ""
echo "  Config:  $CONF_DIR/netpulse.conf"
echo "  Logs:    $LOG_DIR/"
echo "  Status:  netpulse-status"
echo ""
echo "⚠️  Edit $CONF_DIR/netpulse.conf with your WiFi SSIDs and gateway!"
