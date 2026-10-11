# Fedora notes (Dell)

Installed 2026-10-11. Purpose: occasional use for learning Red Hat-style Linux
(dnf, SELinux, firewalld, GNOME). Not a daily system.

## Install
- Fedora 44 Everything netinst, "Fedora Workstation" environment (GNOME), no extras.
- Custom partitioning, Btrfs scheme:
  - p5: /boot, ext4, 1 GiB
  - p6: btrfs volume (label fedora_omarchy-dell), subvolume root -> /
  - p1: shared EFI at /boot/efi, NOT reformatted (Debian and Arch use it too)
- p4: 1 GiB orphan /boot from a failed first attempt. Unused; delete later with a partition tool.
- Root account locked; user mike is an administrator (wheel group, sudo).
- Hostname: fedora-dell

## Boot problem and fix (important)
- Symptom: F12 -> Fedora showed a GRUB menu with only Debian. Fedora's kernel had been
  installed onto the shared EFI partition, in systemd-boot format, not into /boot.
- Cause: kernel-install picks the first of /efi, /boot, /boot/efi that has loader/entries.
  Arch's systemd-boot had created loader/entries on the shared EFI partition, so Fedora used it.
- Check: sudo kernel-install inspect   (look at "Boot Root")
- Fix:
  printf 'BOOT_ROOT=/boot\nlayout=bls\n' | sudo tee /etc/kernel/install.conf
  sudo kernel-install add <version> /usr/lib/modules/<version>/vmlinuz
- Then removed Fedora's old copies from /boot/efi (loader/entries/<machine-id>-*.conf and /boot/efi/<machine-id>/).
- Result: F12 -> Fedora boots Fedora's own GRUB with Fedora entries. Independent of Arch's bootloader.
- Lesson: on a shared EFI partition, check where each distro's kernel installer writes before the first update.

## Booting
- Default boot is Debian's GRUB. Use F12 -> Fedora.
- Fedora no longer appears in Arch's "Linux Boot Manager" menu (expected).

## Notes for later
- Hyprland is not in Fedora's official repos (F43/F44); available via COPR (e.g. ashbuk/Hyprland-Fedora).
  Third-party; check version >= 0.55 (Lua config) with dnf info before installing. Not installed.
- SELinux and firewalld are on by default (good Linux+ practice material).
- Tailscale: not installed yet (official dnf repo, as on Debian).
