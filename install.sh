#!/bin/sh
# install.sh: turn a fresh base Arch Linux into my desktop setup.
#
#   Run as root, inside arch-chroot or on the installed system (see README.md):
#     sh install.sh
#
# Safe to run again: it only changes what differs. It never touches partitions,
# and files it replaces are first copied to /root/dotfiles-backup-<date>.

set -eu
user=f9c6d9
timezone=America/Sao_Paulo
board="A520M DS3H V2"

repo=$(cd "$(dirname "$0")" && pwd)
home=/home/$user
backup=/root/dotfiles-backup-$(date +%Y%m%d-%H%M%S)
stage=""
problems=""

say()  { printf '\n\033[1;36m==> %s\033[0m\n' "$1"; }
warn() { printf '\033[1;33mwarning: %s\033[0m\n' "$1" >&2; problems="$problems
  - $1"; }
die()  { printf '\033[1;31merror: %s\033[0m\n' "$1" >&2; exit 1; }
as_user() { su -s /bin/sh "$user" -c "$1"; }
trap '[ -z "$stage" ] || rm -rf "$stage"' EXIT

# put <file> <target>: copy a file, saving the old one if it is different
put() {
	cmp -s "$1" "$2" && return 0
	if [ -e "$2" ]; then
		mkdir -p "$backup$(dirname "$2")"
		cp -p "$2" "$backup$2"
	fi
	mkdir -p "$(dirname "$2")"
	cp "$1" "$2"
}

# --- checks
[ "$(id -u)" = 0 ] || die "run this as root: sudo sh install.sh"
[ -f /etc/arch-release ] || die "this is not Arch Linux"
case "$(awk '$2 == "/" { t = $3 } END { print t }' /proc/mounts)" in
	overlay|tmpfs) die "this is the live USB. Install the base system first (see README.md)" ;;
esac
[ "$(cat /sys/class/dmi/id/board_name 2>/dev/null)" = "$board" ] || [ "${ANY_PC:-}" = 1 ] ||
	die "made for a $board. Read the scripts first; ANY_PC=1 skips this check"
grep -q ' /boot/efi vfat ' /proc/mounts || die "the EFI partition is not mounted in /boot/efi"
[ -s "$repo/packages.txt" ] || die "packages.txt is missing, clone the whole repository"

say "Packages"
# shellcheck disable=SC2046
pacman -Syu --needed --noconfirm $(cat "$repo/packages.txt") || die "some packages were not installed"
# shellcheck disable=SC2046
pacman -D -q --asexplicit $(cat "$repo/packages.txt") >/dev/null
extra=$(pacman -Qqe | grep -vxF -f "$repo/packages.txt" -f "$repo/aur.txt" || true)
# shellcheck disable=SC2086
[ -z "$extra" ] || echo "Installed, but not part of this setup (left alone):" $extra

say "User"
if ! id "$user" >/dev/null 2>&1; then
	useradd -m -G wheel -s /usr/bin/zsh "$user"
fi
if [ "$(passwd -S "$user" | cut -d' ' -f2)" != P ]; then
	echo "Choose a password for $user:"
	passwd "$user" || die "$user needs a password. Run this again"
fi
usermod -aG wheel -s /usr/bin/zsh "$user"

say "System files"
for f in "$repo"/etc/sudoers.d/*; do
	visudo -cqf "$f" || die "$f is not valid"
done
find "$repo/etc" -type f | while read -r f; do
	put "$f" "/etc/${f#"$repo"/etc/}"
done
for f in "$repo"/etc/sudoers.d/*; do chmod 440 "/etc/sudoers.d/${f##*/}"; done
put "$repo/usr/local/sbin/usb-mount" /usr/local/sbin/usb-mount
chmod 755 /usr/local/sbin/usb-mount
ln -sf "/usr/share/zoneinfo/$timezone" /etc/localtime
sed -i 's/^#\(en_US\|pt_BR\)\(\.UTF-8 UTF-8\)/\1\2/' /etc/locale.gen
locale-gen >/dev/null || warn "the languages were not generated"
# arch-chroot keeps its own file mounted here; README.md makes the link from outside
grep -q ' /etc/resolv.conf ' /proc/mounts ||
	ln -sf ../run/systemd/resolve/stub-resolv.conf /etc/resolv.conf

say "Services"
while read -r svc; do
	systemctl enable -q "$svc" || warn "could not enable $svc"
done < "$repo/services.txt"

say "Home folder"
find "$repo/home" -type f | while read -r f; do
	old=$home/${f#"$repo"/home/}
	[ -e "$old" ] && ! cmp -s "$f" "$old" || continue
	mkdir -p "$backup$(dirname "$old")"
	cp -p "$old" "$backup$old"
done
stage=$(mktemp -d)
cp -a "$repo/home/." "$stage/"
chown -R "$user:$user" "$stage"
chmod 755 "$stage"
as_user "cp -a '$stage/.' '$home/'
	mkdir -p ~/vault/documents ~/vault/downloads ~/vault/screenshots ~/.local/state/zsh ~/projects/scratch"
# Qt programs (Flameshot, qBittorrent) only look for the chosen cursor in ~/.icons
[ -e "$home/.icons" ] || as_user "ln -s .local/share/icons ~/.icons" ||
	warn "could not link ~/.icons, Qt programs will show the wrong cursor"

say "AUR packages"
# built as the normal user, then installed; built again when the AUR has a newer version
while read -r p <&3; do
	b=$home/.cache/aur-build
	rm -rf "$b"
	as_user "mkdir -p '$b' && git clone -q --depth 1 https://aur.archlinux.org/$p.git '$b/$p'" ||
		{ warn "could not download $p"; continue; }
	new=$(awk -F' = ' '/^\tpkgver/ { v = $2 } /^\tpkgrel/ { r = $2 } /^\tepoch/ { e = $2 ":" }
		END { print e v "-" r }' "$b/$p/.SRCINFO")
	old=$(pacman -Q "$p" 2>/dev/null | cut -d' ' -f2)
	if [ -n "$old" ] && [ "$(vercmp "$new" "$old")" -le 0 ]; then
		echo "$p $old is up to date"
		continue
	fi
	echo "Building $p $new"
	# -d: lemonbar asks for a "pod2man" package that does not exist. The program is part
	# of perl, in core_perl. Everything these packages need is in packages.txt
	as_user "cd '$b/$p' && PATH=\$PATH:/usr/bin/core_perl PKGDEST='$b/out' makepkg -d --noconfirm" &&
		pacman -U --noconfirm "$b"/out/"$p"-[0-9]*.pkg.tar.zst ||
		warn "$p was not installed"
done 3< "$repo/aur.txt"
rm -rf "$home/.cache/aur-build"

say "oh-my-zsh"
[ -d "$home/.oh-my-zsh" ] ||
	as_user "git clone -q --depth 1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh" ||
	warn "oh-my-zsh was not installed"

say "Neovim"
as_user "nvim --headless '+PlugInstall --sync' +qa" >/dev/null 2>&1 &&
	[ -d "$home/.config/nvim/plugged/nvim-lspconfig" ] ||
	warn "the Neovim plugins were not installed, run :PlugInstall in nvim"

say "Boot"
mkinitcpio -P || warn "mkinitcpio reported errors, read them before rebooting"
[ -e /boot/efi/EFI/Arch/grubx64.efi ] ||
	grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=Arch ||
	warn "GRUB was not installed: do not reboot before fixing it"
grub-mkconfig -o /boot/grub/grub.cfg || warn "the boot menu was not updated"
grep -qi windows /boot/grub/grub.cfg 2>/dev/null ||
	warn "Windows is not in the boot menu. Common inside arch-chroot: run this script again after the first boot. Until then, use F12"

say "Finished"
[ ! -d "$backup" ] || echo "Replaced files were saved in $backup"
[ -z "$problems" ] || printf 'Check these:%s\n' "$problems"
echo "Now reboot, log in as $user and type: x"
