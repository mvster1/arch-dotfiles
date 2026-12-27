#!/bin/sh
# update.sh: copy the current state of this PC into the repository.
#
#   Run as the normal user, then review and upload:
#     ./update.sh && git diff
#     git add -A && git commit -m "Update" && git push
#
# It refreshes files that are already here, plus anything new in ~/vault/scripts.
# To track another file, copy it once into home/ or etc/ at the same path.
# services.txt is kept by hand.

set -eu
cd "$(dirname "$0")"
[ "$(id -u)" != 0 ] || { echo "run this as your normal user" >&2; exit 1; }

pacman -Qqen | LC_ALL=C sort > packages.txt
pacman -Qqem | grep -v -e '-debug$' | LC_ALL=C sort > aur.txt

find home etc usr -type f | while read -r f; do
	case "$f" in
		# rewritten by theme-toggle on every switch
		home/.config/alacritty/theme.toml|home/.config/rofi/colors.rasi) continue ;;
		home/.config/xsettingsd/xsettingsd.conf) continue ;;
		home/.local/share/applications/theme-toggle.desktop) continue ;;
		home/.local/share/icons/default/index.theme) continue ;;
		home/*) live=$HOME/${f#home/} ;;
		# kept by hand: only root can read the sudo rules
		etc/sudoers.d/*) continue ;;
		*) live=/$f ;;
	esac
	if [ ! -e "$live" ]; then echo "gone from the system: $f (delete it here too?)"
	elif [ ! -r "$live" ]; then echo "cannot read: $live"
	else cp -L "$live" "$f"; fi
done
# mousepad lists the documents that were open; keep their paths out of here
sed -i "s/^session=.*/session=['1;;+']/" home/.config/glib-2.0/settings/keyfile
cp -p "$HOME"/vault/scripts/* home/vault/scripts/
for d in "$HOME"/.config/mozilla/firefox/*.default-esr; do
	[ ! -e "$d/user.js" ] || cp "$d/user.js" firefox/
	[ ! -e "$d/chrome/userChrome.css" ] || cp "$d/chrome/userChrome.css" firefox/chrome/
done

git status --short
