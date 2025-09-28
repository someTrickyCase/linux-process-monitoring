#!/bin/bash

set -e

echo "=== Installing Process Monitoring System ==="

#Create directories
echo "Creating script directory..."
sudo mkdir -p /usr/local/lib/monitoring
sudo chmod 755 /usr/local/lib/monitoring

# Copy scripts
echo "Installing scripts..."
sudo cp monitoring.sh /usr/local/lib/monitoring/
sudo cp uninstall.sh /usr/local/lib/monitoring/
sudo chmod 755 /usr/local/lib/monitoring/*.sh

# Create symlinks
echo "Creating symlinks..."
sudo ln -sf /usr/local/lib/monitoring/monitoring.sh /usr/local/bin/monitoring
sudo ln -sf /usr/local/lib/monitoring/uninstall.sh /usr/local/bin/monitoring-uninstall

# Configuration
echo "Installing configuration..."
sudo mkdir -p /etc/monitoring
sudo cp monitoring.conf /etc/monitoring/
sudo chmod 644 /etc/monitoring/monitoring.conf

# Systemd units
echo "Installing systemd units..."
sudo cp systemd/monitoring.service /etc/systemd/system/
sudo cp systemd/monitoring.timer /etc/systemd/system/
sudo chmod 644 /etc/systemd/system/monitoring.*

# Create data files
echo "Creating data files..."
sudo touch /var/log/monitoring.log
sudo touch /var/run/monitoring.state
sudo chmod 644 /var/log/monitoring.log /var/run/monitoring.state

# Activation
echo "Enabling services..."
sudo systemctl daemon-reload
sudo systemctl enable monitoring.timer
sudo systemctl start monitoring.timer

echo "=== Installation completed successfully! ==="
echo ""
echo "Files installed:"
echo "  Scripts:       /usr/local/lib/monitoring/"
echo "  Symlinks:      /usr/local/bin/monitoring"
echo "                 /usr/local/bin/monitoring-uninstall"
echo "  Configuration: /etc/monitoring/monitoring.conf"
echo "  Systemd units: /etc/systemd/system/monitoring.{service,timer}"
echo ""
echo "Usage:"
echo "  Manual run:    sudo monitoring"
echo "  Uninstall:     sudo monitoring-uninstall"
echo "  Check status:  sudo systemctl status monitoring.timer"