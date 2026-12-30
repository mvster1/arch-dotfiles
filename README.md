# Arch dotfiles

My desktop PC setup: Arch Linux with bspwm, next to Windows. One script takes a fresh base
Arch to exactly this state: packages, services, system settings, desktop and scripts.
Based on my [Alpine laptop setup](https://github.com/mvster1/dotfiles).

Made for one machine; `install.sh` refuses to run on another motherboard.

| Part | This PC | What the setup does for it |
|---|---|---|
| Motherboard | Gigabyte A520M DS3H V2, UEFI, Secure Boot off | GRUB, next to Windows |
| CPU | AMD Ryzen 5 4600G, 6 cores, 12 threads | `amd-ucode`; temperature on the bar (`k10temp`) |
| GPU | NVIDIA GTX 1650 (TU117) | `nvidia-open`; usage and temperature on the bar |
| Memory | 16 GB DDR4-3200 | up to 8 GB of compressed swap in RAM (zram) |
| Disk | Kingston A400 240 GB, SATA | weekly TRIM; temperature on the bar (`drivetemp`) |
| Main monitor | Samsung LS27DG30X, DisplayPort | 1920x1080 at 180 Hz, on the left, desktops 1 to 10 |
| Second monitor | LG 20EN33, HDMI | 1600x900 at 60 Hz, on the right, its own desktops 1 to 10 |
| Network | Realtek Gigabit, cable only | systemd-networkd, Cloudflare DNS |
| Sound | Realtek ALC897, and HDMI/DisplayPort | PipeWire, 44.1 and 48 kHz without conversion |
| Keyboard | ABNT2 | `br-abnt2` |
| Mouse | Logitech G305 | natural scrolling, no acceleration |
| Others | USB webcam | works without setup |

It has no Wi-Fi, Bluetooth, battery or touchpad, so the laptop's menus for those are gone.

| | |
|---|---|
| Window manager | bspwm, sxhkd, picom (can be turned off in the launcher) |
| Bar | lemonbar, on both monitors |
| Launcher and menus | rofi |
| Terminal and shell | alacritty, zsh with oh-my-zsh |
| Editor | neovim with vim-plug; ruff and ty for Python |
| Files and images | pcmanfm (right-click to compress or extract, with xarchiver), feh |
| Browser | Firefox ESR, from the AUR (`firefox-esr-bin`) |
| Text files | mousepad |
| Theme | adw-gtk3 and Faenza icons (light toolbar icons in dark mode), light or dark, through xsettingsd |
| Cursor | Capitaine at 20 px, white in dark mode and dark in light mode |
| Fonts | Noto Sans for programs and web pages, IBM Plex Mono for the terminal and rofi, Noto Sans Mono for other monospace text; the bar uses misc-fixed |
| Wallpaper and borders | Sunbather gradient, a light and a dark copy that follow the theme; only the focused window gets a coloured border (light grey in dark mode, blue in light mode), the others are black |
| Clipboard | text and image history in rofi, kept in memory for the session |
| Music | spotatui (Spotify Premium) |
| File sharing | Nicotine+, qBittorrent |
| Lock and screensaver | none; the screens stay on until turned off by hand |
| Screen recording | SimpleScreenRecorder |

## Installing from zero

Windows stays. Arch goes in new space taken from the end of `C:`.
**Back up first**: resizing partitions can go wrong.

### 1. In Windows

1. Open Disk Management, right-click `C:`, **Shrink Volume**, and take about `81920` MB (80 GB).
   Leave the new space unallocated. If Windows offers less, it has files it cannot move:
   turn off System Protection and the page file, restart and try again.
2. Make Windows keep the clock in UTC, like Linux, or the time will be wrong after each switch.
   In a terminal as administrator:
   ```bat
   reg add HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
   ```
3. Write the [Arch ISO](https://archlinux.org/download/) to a USB drive.

### 2. Partition

Boot the USB (`F12` at startup, the UEFI entry). The cable gives internet by itself.

```sh
loadkeys br-abnt2
disk=$(ls /dev/disk/by-id/ata-KINGSTON_SA400S37240G_* | grep -v part); echo "$disk"
lsblk -o NAME,SIZE,FSTYPE,PARTTYPENAME "$disk"
```

This must print one disk, with four partitions: EFI (100 MB, vfat), Microsoft reserved,
Windows (ntfs) and recovery (ntfs). **Never format any of those four.** If it doesn't match,
stop here.

Create the Arch partition in the free space and format only that one:

```sh
sgdisk -n 0:0:0 -t 0:8304 -c 0:arch "$disk"
partprobe "$disk"; udevadm settle
lsblk -o NAME,SIZE,FSTYPE /dev/disk/by-partlabel/arch
```

It must show one partition of about 80 GB with no FSTYPE. Then:

```sh
mkfs.ext4 -L arch /dev/disk/by-partlabel/arch
mount /dev/disk/by-partlabel/arch /mnt
mount --mkdir "$disk-part1" /mnt/boot/efi
```

### 3. Install

```sh
pacstrap -K /mnt base linux linux-firmware amd-ucode git
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt git clone https://github.com/mvster1/arch-dotfiles.git /root/arch-dotfiles
arch-chroot /mnt sh /root/arch-dotfiles/install.sh
```

It asks for a password for `f9c6d9`, and ends with a list of anything that needs attention.
Then:

```sh
arch-chroot /mnt passwd
ln -sf ../run/systemd/resolve/stub-resolv.conf /mnt/etc/resolv.conf
umount -R /mnt
reboot
```

If Windows starts instead of the boot menu, press `F12` and pick "Arch".

### 4. By hand

Log in as `f9c6d9` and type `x` to start the desktop. Then:

- `gh auth login` and `gh auth setup-git`, for GitHub
- the repository in its normal place, so it can be updated:
  ```sh
  git clone https://github.com/mvster1/arch-dotfiles.git ~/vault/dotfiles
  cd ~/vault/dotfiles
  git config user.name mvster1
  git config user.email 146800336+mvster1@users.noreply.github.com
  ```
- if Windows was missing from the boot menu: `sudo sh ~/vault/dotfiles/install.sh`
- Claude Code: `curl -fsSL https://claude.ai/install.sh | bash`, then pick **Desktop** in `/theme` so it follows
  light/dark mode. `Enter` adds a line and `ctrl + Enter` sends
- Firefox: add-ons, bookmarks and logins. For smaller toolbars, set `browser.compactmode.show` to `true` in
  `about:config`, then Customize Toolbar > Density > Compact. Its font comes from `ui_font` in `theme-toggle`.
  To turn off its animations, open it once, close it and run
  `cp -r ~/vault/dotfiles/firefox/* ~/.config/mozilla/firefox/*.default-esr/`
- smaller cursors: `~/vault/scripts/cursor-size 20`, from inside the desktop
- `spotatui`, to log in to Spotify
- sound: pick the output with `wpctl status` and `wpctl set-default <number>`
- **TV panel** (optional): clone its private repository to `~/vault/tv-control`, run
  `ln -s ~/vault/tv-control/tv ~/.local/bin/tv` and restore `~/.ssh/tv` and `~/.ssh/config`.
  It shows up in the launcher after that

Passwords, keys and browser data are not in this repository.

## Everyday use

| Keys | Action |
|---|---|
| `ctrl + alt + t` | terminal |
| `alt + e` | launcher, also opens **Power menu**, **USB drives**, **Webcam**, **Cursor theme**, **Toggle light mode** and **Disable picom** |
| `super + e` | file manager |
| `super + v` | clipboard history: `Enter` pastes, `alt + delete` removes |
| `alt + '` | screenshot |
| `alt + b` | hide or show the bar |
| `alt + q` | close window |
| `alt + tab` | last used window; hold `alt` and keep tapping `tab` for the others (`shift`: backwards) |
| `alt + o` / `alt + shift + o` | go to the other monitor / send the window there |
| `alt + j` / `alt + k` | previous / next desktop, crossing to the other monitor at the ends |
| `super + 1` to `super + 0` | go to desktop 1 to 10 of the monitor in use (or click one in either bar) |
| `alt + shift + j` / `alt + shift + k` | move window to previous / next desktop, also across monitors |
| `alt + t` / `alt + s` / `alt + f` | tiled / floating / fullscreen |
| `alt + z` | one window at a time, on or off |
| `alt + F1` / `F2` / `F3` / `F4` | mute / volume down / volume up / mute microphone |
| `ctrl + alt + r` / `ctrl + alt + q` | restart / quit bspwm |

The rest is in [`sxhkdrc`](home/.config/sxhkd/sxhkdrc).

## What is where

| Path | Contents |
|---|---|
| `install.sh` | sets everything up |
| `update.sh` | copies the PC's current state into this repository |
| `packages.txt` | packages from Arch |
| `aur.txt` | packages from the AUR, written by other users; `install.sh` builds and updates them |
| `services.txt` | services to enable |
| `home/` | copied to the home folder |
| `etc/` | copied to `/etc` |
| `firefox/` | turns off Firefox's animations, copied by hand |
| `usr/` | the helper that mounts USB drives, copied to `/usr/local/sbin` |

## Updating

`sudo pacman -Syu` updates Arch. Running `install.sh` again also updates the AUR packages, but
puts back this repository's version of every file, so save changes first:

```sh
cd ~/vault/dotfiles
./update.sh
git diff
git add -A && git commit -m "Update" && git push
```

To track a new file, copy it once into `home/` or `etc/` at the same path. The sudo rules and
`services.txt` are not updated by the script, so edit those here by hand.
Check `git diff` for anything private before uploading.
