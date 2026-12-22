#!/usr/bin/env bash
# Screen brightness without extra tools: read from the kernel, set through logind.
# Used by the menu and hypridle.

device=intel_backlight
path=/sys/class/backlight/$device
saved=$XDG_RUNTIME_DIR/brightness-before-dim

now=$(<"$path/brightness")
max=$(<"$path/max_brightness")
low=$((max * 5 / 100))

write() {
	busctl call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
		org.freedesktop.login1.Session SetBrightness ssu backlight "$device" "$1"
}

case "$1" in
get)
	echo $(((now * 100 + max / 2) / max))
	;;
set)
	[[ $2 =~ ^[0-9]{1,3}$ ]] || exit 1
	value=$((10#$2 * max / 100))
	# Never fully dark
	((value < low)) && value=$low
	((value > max)) && value=$max
	write "$value"
	;;
dim)
	if ((now > low)); then
		echo "$now" >"$saved"
		write "$low"
	fi
	;;
restore)
	if [ -e "$saved" ]; then
		write "$(<"$saved")"
		rm "$saved"
	fi
	;;
*)
	echo "usage: $0 get|set PERCENT|dim|restore" >&2
	exit 1
	;;
esac
