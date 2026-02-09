#!/bin/bash
# NetPulse Uninstaller
set -euo pipefail

if [ "$EUID" -ne 0 ]; then
    echo "ERROR: Please run as root"
    exit 1
fi

echo "Stopping services..."
for svc in netpulse-guardian netpulse-watchdog netpulse-recovery netpulse-tuner; do
    systemctl stop "$svc" 2>/dev/null || true
    systemctl disable "$svc" 2>/dev/null || true
done

echo "Removing files..."
rm -f /etc/systemd/system/netpulse-*.service
rm -f /usr/local/bin/netpulse-status
rm -rf /opt/netpulse

systemctl daemon-reload

echo "Config and logs preserved at:"
echo "  /etc/netpulse/"
echo "  /var/log/netpulse/"
echo ""
echo "NetPulse uninstalled."
