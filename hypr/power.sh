#!/usr/bin/env bash
# Shared by the menu and hypridle

lock() {
	pidof -q hyprlock || setsid -f hyprlock >/dev/null 2>&1
}

case "$1" in
lock)
	lock
	;;
sleep)
	lock
	sleep 1
	systemctl suspend
	;;
restart)
	systemctl reboot
	;;
shutdown)
	systemctl poweroff
	;;
*)
	echo "usage: $0 lock|sleep|restart|shutdown" >&2
	exit 1
	;;
esac
