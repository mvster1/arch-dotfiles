#!/bin/sh
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="/tmp/cache-$(id -u)"
export MOZ_USE_XINPUT2=1

# the cache above is in RAM; keep compiled shaders on the SSD, or games redo them every boot
export __GL_SHADER_DISK_CACHE_PATH="$XDG_STATE_HOME/nvidia"
mkdir -p "$__GL_SHADER_DISK_CACHE_PATH"

# set up the monitors; the names are used by bspwmrc
read -r MAIN_OUTPUT SIDE_OUTPUT <<NAMES
$("$HOME/vault/scripts/monitors")
NAMES
export MAIN_OUTPUT SIDE_OUTPUT
# with two refresh rates, vsync follows the 180 Hz one
[ -z "$MAIN_OUTPUT" ] || export __GL_SYNC_DISPLAY_DEVICE="$MAIN_OUTPUT"

# tells the systemd user session (sound, portals) about this display
for f in /etc/X11/xinit/xinitrc.d/?*.sh; do
	# shellcheck disable=SC1090
	[ -x "$f" ] && . "$f"
done

exec bspwm
