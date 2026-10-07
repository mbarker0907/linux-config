#!/bin/bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "==> Restoring mkinitcpio configuration..."
sudo install -Dm644 \
    "$REPO_DIR/system/mkinitcpio/mkinitcpio.conf" \
    /etc/mkinitcpio.conf

echo "==> Restoring pacman configuration..."
sudo install -Dm644 \
    "$REPO_DIR/system/pacman/pacman.conf" \
    /etc/pacman.conf

echo "==> Restoring zram configuration..."
sudo install -Dm644 \
    "$REPO_DIR/system/systemd/zram-generator.conf" \
    /etc/systemd/zram-generator.conf

echo "==> Restoring UFW configuration..."
sudo install -Dm644 \
    "$REPO_DIR/system/ufw/ufw.conf" \
    /etc/ufw/ufw.conf

sudo install -Dm644 \
    "$REPO_DIR/system/ufw/defaults.conf" \
    /etc/default/ufw

echo "==> Restoring sudo configuration..."
sudo install -Dm440 \
    "$REPO_DIR/system/sudoers/00_mike" \
    /etc/sudoers.d/00_mike

echo "==> Checking sudo configuration..."
sudo visudo -cf /etc/sudoers

echo
echo "==> System configuration restored."
echo "    Firewall rules are NOT applied automatically."
echo "    Run system/ufw/rules.sh separately after networking is working."
