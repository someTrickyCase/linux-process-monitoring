#!/bin/bash

echo "=== Uninstalling Process Monitoring System ==="

# Stop services
echo "Stopping services..."
sudo systemctl stop monitoring.timer 2>/dev/null || true
sudo systemctl disable monitoring.timer 2>/dev/null || true
sudo systemctl stop monitoring.service 2>/dev/null || true

# Remove systemd units
echo "Removing systemd units..."
sudo rm -f /etc/systemd/system/monitoring.service
sudo rm -f /etc/systemd/system/monitoring.timer

# Remove symlinks
echo "Removing symlinks..."
sudo rm -f /usr/local/bin/monitoring
sudo rm -f /usr/local/bin/monitoring-uninstall

# Remove main script directory
echo "Removing scripts directory..."
sudo rm -rf /usr/local/lib/monitoring/

# Remove configuration (optional)
read -p "Remove configuration files? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    sudo rm -rf /etc/monitoring/
    echo "Configuration removed."
else
    echo "Configuration preserved in /etc/monitoring/"
fi

# Remove data files (optional)
read -p "Remove log and state files? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    sudo rm -f /var/log/monitoring.log
    sudo rm -f /var/run/monitoring.state
    echo "Data files removed."
else
    echo "Data files preserved."
fi

# Update systemd
echo "Reloading systemd..."
sudo systemctl daemon-reload
sudo systemctl reset-failed

echo "=== Uninstallation completed! ==="