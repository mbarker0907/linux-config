#!/bin/bash
set -e

echo "==> Enabling system services..."

sudo systemctl enable --now NetworkManager.service
sudo systemctl enable --now bluetooth.service
sudo systemctl enable --now ollama.service
sudo systemctl enable --now power-profiles-daemon.service
sudo systemctl enable --now sddm.service
sudo systemctl enable --now tailscaled.service
sudo systemctl enable --now ufw.service

echo
echo "==> Enabling user services..."

systemctl --user enable --now syncthing.service

echo
echo "==> Services enabled."
