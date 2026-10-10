# Debian 13 (trixie) on the Dell: notes

## Install
- Debian 13.7.0 netinst from a Ventoy stick. The graphical installer's Continue button was off-screen on this laptop display; the text installer worked.
- Partitions: p2 (ext4, label `debian`) as `/`, formatted. p1 is the shared EFI partition, mounted at `/boot/efi`, NOT formatted. p3 (Arch) and the old Fedora partitions untouched. No swap.
- A root password was set, so `sudo` was not installed: `su -`, `apt install sudo`, `usermod -aG sudo mike`, then log in again.
- The installer had no Albania time zone: `sudo timedatectl set-timezone Europe/Tirane`.
- Networking is the traditional `ifupdown` (`/etc/network/interfaces`, interface `enx00e04c69805a`, DHCP). NetworkManager is not installed.

## Package sources
- `/etc/apt/sources.list` (deb.debian.org, `main non-free-firmware`).
- Backports: `/etc/apt/sources.list.d/trixie-backports.list` containing `deb http://deb.debian.org/debian trixie-backports main`.
- Hyprland 0.55.2 comes from backports: `apt install -t trixie-backports hyprland xdg-desktop-portal-hyprland hyprpaper hyprland-guiutils`. Start with `start-hyprland`.

## Lessons
- Installing with `-t trixie-backports` also pulls newer backports libraries (libatk, libpipewire). Later installs from stable then fail with "Unsatisfied dependencies ... but X~bpo13 is to be installed". Fix: simulate with `-s` first, then install the whole family with `-t trixie-backports`.
- Headset mic profile missing after the audio install (`RegisterProfile() failed: NotPermitted` in the wireplumber log). Fix: `sudo systemctl restart bluetooth`, then `systemctl --user restart wireplumber`, then reconnect the headset. Pick mSBC for the headset profile.
- `wpctl status` right after a restart can show no devices; wait a few seconds.
- Hyprland regenerates `~/.config/hypr/hyprland.conf` when it is missing. With `hyprland.lua` present, the Lua config loaded with no `hyprctl configerrors`.
- `cp -a src dest` when `dest` already exists nests `src` inside it.
- Kernel log: missing firmware `TIAS2781RCA2.bin` (internal speaker amplifier); no internal speaker sink on Debian 13. Headset works. Arch had working speakers.
- Skipped the `firmware-linux` bundle: the installer already added the firmware for this hardware (see packages-manual.txt).
- `bat` and `fd-find` install as `batcat` and `fdfind`; symlinked into `~/.local/bin`.
- Neovim in stable is 0.10.4, which lacks `vim.pack`, so current kickstart.nvim will not run on it.

## Boot
- UEFI boot order has `debian` first. GRUB also lists the old Fedora. Arch boots through systemd-boot entries; Limine is not set up yet.
<LeftMouse>## Speakers
- Laptop speakers don't work on Debian yet. `firmware-misc-nonfree` installed and the TAS2781 firmware errors in dmesg went away, but there is still no sound. Not solved; headset and HDMI audio work. Arch's speakers worked.
- `packages.txt` is built from /var/log/apt/history.log (only `apt install` commands I typed).

## Network (2026-10-10)
- Tailscale name `dell-debian`, IP `100.67.57.7` (new device; Arch is `archlinux` / `100.64.62.27`, same hardware, one OS at a time).
- Same Dell MAC and reserved local IP `192.168.0.96` as Arch.
- SSH server installed (service `ssh`), no `ufw` (nftables only), no SSH key yet (`ssh-keygen`, then `ssh-copy-id` to the others).
- TODO: copy this into homelab_network_reference.md from Arch.
