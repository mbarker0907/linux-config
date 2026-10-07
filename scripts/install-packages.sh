#!/bin/bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "==> Installing official Arch packages..."
sudo pacman -S --needed - < "$REPO_DIR/packages/native.txt"

echo
echo "==> Installing AUR helper..."
if ! command -v yay >/dev/null 2>&1; then
    sudo pacman -S --needed base-devel git
    git clone https://aur.archlinux.org/yay.git /tmp/yay
    (
        cd /tmp/yay
        makepkg -si
    )
    rm -rf /tmp/yay
fi

echo
echo "==> Installing AUR packages..."
yay -S --needed - < "$REPO_DIR/packages/aur.txt"

echo
echo "==> Package installation complete."
