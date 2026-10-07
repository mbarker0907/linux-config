# Arch Linux Configuration

This repository contains the deliberate configuration needed to reproduce
my Arch Linux desktop environment after a fresh installation.

## Restore order

1. Install Arch Linux and create the target user.
2. Establish the disk/filesystem layout and mount points.
3. Install the base system and bootloader.
4. Install packages from `packages/native.txt`.
5. Install AUR helper and packages from `packages/aur.txt`.
6. Apply system configuration from `system/`.
7. Enable required system services.
8. Restore user configuration from `home/`.
9. Restore Hyprland configuration from its separate repository.
10. Restore personal projects and large data from external backups.
11. Reboot and verify the system.

## Deliberately not included

- Browser profiles and caches
- Package caches
- Game saves
- Steam games
- Large application binaries
- Personal ROM/media libraries
- Secrets and credentials
- Machine-specific identifiers
- VoxType configuration
