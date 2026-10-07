#!/bin/bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "========================================"
echo " Arch Linux configuration restore"
echo "========================================"
echo

echo "==> Installing packages..."
"$REPO_DIR/scripts/install-packages.sh"

echo
echo "==> Restoring system configuration..."
"$REPO_DIR/scripts/restore-system.sh"

echo
echo "==> Restoring user configuration..."
"$REPO_DIR/scripts/restore-user.sh"

echo
echo "==> Applying firewall rules..."
"$REPO_DIR/system/ufw/rules.sh"

echo
echo "==> Enabling services..."
"$REPO_DIR/scripts/enable-services.sh"

echo
echo "========================================"
echo " Restore complete"
echo "========================================"
echo
echo "Hyprland is maintained separately."
echo "Clone ~/.config/hypr from its GitHub repository:"
echo
echo "  https://github.com/mbarker0907/hyprland-config.git"
echo
echo "Personal data and large files must be restored separately."
