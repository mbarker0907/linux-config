#!/bin/bash
set -e

# Default firewall policy
ufw default deny incoming
ufw default allow outgoing
ufw default deny routed
ufw logging low

# LocalSend
ufw allow from 192.168.0.0/24 to any port 53317 proto tcp
ufw allow from 192.168.0.0/24 to any port 53317 proto udp

# Syncthing on the local network
ufw allow from 192.168.0.0/24 to any port 22000 proto tcp
ufw allow from 192.168.0.0/24 to any port 22000 proto udp
ufw allow from 192.168.0.0/24 to any port 21027 proto udp

# Syncthing over Tailscale
ufw allow in on tailscale0 to any port 22000 proto tcp

# Tailscale service
ufw allow in on tailscale0 to any port 4242 proto udp
