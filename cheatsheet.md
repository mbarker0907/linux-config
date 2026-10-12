# Linux cheat sheet (Debian / Fedora / Arch)

Search: press /  then type, Enter. n = next match, N = previous. q = quit.
Sections: FILES  TEXT  PERMISSIONS  SERVICES  DISKS  NETWORK  PACKAGES  ARCHIVES  TOOLS  HYPRLAND

## FILES: navigate and manage

```
ls -lah              list everything, human sizes
pwd                  where am I
cd -                 back to the previous directory
cp -r src dst        copy (folders need -r)
mv old new           move or rename
mkdir -p a/b/c       make nested folders
rm -r dir            delete a folder (NO undo, check first)
ln -s target link    symbolic link
find . -name "*.txt" find files by name
file name            what kind of file is this
stat name            size, permissions, timestamps
```

## TEXT: read, search, pipe

```
cat f   less f       show a file / page through it (q quits)
head -n 20 f         first 20 lines
tail -f log          follow a log as it grows
grep -rn "text" dir  search recursively, show line numbers
grep -i  /  -v       ignore case / invert (lines NOT matching)
cmd1 | cmd2          pipe: output of cmd1 becomes input of cmd2
> file               overwrite     >> file   append
2> file              errors only   > file 2>&1   both
sort | uniq -c       count duplicate lines
wc -l                count lines
cut -d: -f1 file     first field, ":" separated
```

## PERMISSIONS and USERS

```
ls -l shows:  -rwxr-xr-x   = type, owner, group, others
r=4  w=2  x=1            644 = rw-r--r--    755 = rwxr-xr-x
chmod 644 f              set exactly      chmod +x f   add execute
chmod u+x f              u=owner g=group o=others a=all
chown user:group f       change owner
id   whoami              who am I, which groups
sudo cmd                 run as root       su -   become root
useradd -m name          new user with home folder (Debian also: adduser)
usermod -aG group name   add to a group (-a matters: without it, groups are replaced)
passwd name              set a password
umask                    default permission mask for new files
chmod 777 = anyone can write. Avoid.
```

## SERVICES and LOGS (systemd)

```
systemctl status NAME            running? last log lines
systemctl start|stop|restart NAME
systemctl enable --now NAME      start now and at every boot
systemctl disable NAME
systemctl is-active NAME
systemctl list-units --failed    what broke
systemctl list-timers            scheduled jobs (cron's modern cousin)
journalctl -u NAME -b            logs for one service, this boot
journalctl -f                    follow logs live
journalctl -p err -b             errors only, this boot
sudo dmesg -T                    kernel messages with readable times
```

## DISKS and STORAGE

```
lsblk -f             disks, partitions, filesystems, mount points
df -h                free space per filesystem
du -sh *             size of each item here
findmnt              what is mounted where
sudo mount dev dir   mount          sudo umount dir
blkid                UUIDs and filesystem types
sudo fdisk -l        partition tables
/etc/fstab           what mounts at boot (a typo here can stop booting)
```

## NETWORK (modern tools)

```
ip a                 addresses            ip r      routes
ss -tulpn            listening ports and the programs using them
ping -c 3 host       reachable?           dig host  DNS lookup
ssh user@host        log in               ssh-keygen -t ed25519 -C "label"
ssh-copy-id host     install your key     scp f host:path
rsync -av src/ dst/  copy only what changed (trailing / on src matters)
curl -I url          headers only         wget url  download
nmcli device wifi connect NAME --ask     Wi-Fi where NetworkManager is used
tailscale status     your tailnet
```

## PACKAGES: the three distros side by side

```
task                  Debian               Fedora               Arch
refresh lists         apt update           (dnf does it itself) pacman -Sy  (never alone)
upgrade everything    apt upgrade          dnf upgrade          pacman -Syu
install               apt install X        dnf install X        pacman -S X
remove                apt remove X         dnf remove X         pacman -R X (-Rns = + deps, configs)
search                apt search X         dnf search X         pacman -Ss X
info                  apt show X           dnf info X           pacman -Si X
installed list        apt list --installed dnf list --installed pacman -Q
who owns a file       dpkg -S /path        rpm -qf /path        pacman -Qo /path
files in a package    dpkg -L X            rpm -ql X            pacman -Ql X
```

```
Debian only:  apt-file search FILE   which package ships a file
              apt install -s X       simulate first (changes nothing)
              apt install -t trixie-backports X   (simulate first; mixing versions breaks)
Arch only:    yay X                  AUR packages
```

## ARCHIVES and SCHEDULING

```
tar -czf a.tar.gz dir/     create     tar -xzf a.tar.gz   extract
tar -tf a.tar.gz           list contents without extracting
zip -r a.zip dir/          unzip a.zip
crontab -e                 edit your scheduled jobs
cron fields:  min hour day-of-month month day-of-week  command
              0 3 * * *   = every day at 03:00
```

## TOOLS YOU USE

```
tmux:   Ctrl+B then   c new window   n / p next / previous
        %  split left/right   "  split top/bottom   d detach
        [  scroll mode (q to leave)
Neovim: Esc = normal mode   i = insert   :w save   :q quit   :wq save+quit   :q! quit, discard
        /text search (n next)   dd delete line   yy copy line   p paste   u undo
git:    git status -sb   git add FILE   git commit -m "msg"   git push   git pull
        git diff   git log --oneline   git restore FILE (undo edits)
help:   man cmd   cmd --help   tldr cmd
```

## HYPRLAND (from your config)

```
Super+Q  terminal           Super+W  close window       Super+M  exit Hyprland
Super+R  launcher           Super+F  fullscreen
Super+H/J/K/L  focus left/down/up/right
Super+Ctrl+arrows  move window
Super+1..0  workspace       Super+Shift+1..0  move window there
Super+S  scratchpad         Super+Shift+S  send window to scratchpad
Super+T  Bluetooth          Super+Y  audio mixer
Super+Shift+A  Claude       Super+Shift+W  WhatsApp
Super+Shift+L  LFS101       Super+Shift+U  Warren
Super+right-drag  resize    Super+left-drag  move (with the mouse)
Super+/  this cheat sheet
```
