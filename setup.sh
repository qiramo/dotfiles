#!/usr/bin/env bash
# Sets up a fresh Arch install the way I like it. Safe to run again any time:
# it only does what's missing. On a new machine, put this folder at ~/.config,
# then run ~/.config/setup.sh as your normal user.
set -euo pipefail

packages=(
	# System
	base base-devel linux linux-firmware sudo iwd polkit man-db pacman-contrib

	# Desktop
	hyprland hypridle hyprlock quickshell kitty firefox

	# Sound
	pipewire pipewire-audio wireplumber sof-firmware

	# Tools
	git neovim fzf ripgrep htop cloc unzip zip

	# Programming
	zig zls love raylib sdl_image sdl_ttf

	# Virtual machines
	qemu-desktop edk2-ovmf
)

# Only for Intel machines
if grep -q GenuineIntel /proc/cpuinfo; then
	packages+=(intel-ucode vulkan-intel)
fi

config=$HOME/.config
step() { printf '\n❯ %s\n' "$1"; }

if [ "$EUID" = 0 ]; then
	echo "Run this as your normal user. It asks for sudo when needed." >&2
	exit 1
fi
if [ ! -e /etc/arch-release ] || [ "$(realpath "$(dirname "$0")")" != "$(realpath "$config")" ]; then
	echo "This is for Arch, and has to be in $config." >&2
	exit 1
fi

step "Packages"
sudo pacman -Syu --needed "${packages[@]}"

step "Fonts"
fonts=$HOME/.local/share/fonts
if [ ! -e "$fonts/maple/MapleMonoNL[wght].ttf" ]; then
	tmp=$(mktemp -d)
	trap 'rm -rf "$tmp"' EXIT
	curl -fL# -o "$tmp/maple.zip" \
		https://github.com/subframe7536/maple-font/releases/download/v7.9/MapleMonoNL-Variable.zip
	echo "bfc2d8a46050e8d73da7c09a59badac1ec6ebd2cff6783548f9005ce5425b84f  $tmp/maple.zip" | sha256sum -c --quiet
	mkdir -p "$fonts/maple"
	unzip -qo "$tmp/maple.zip" -d "$fonts/maple"
fi
# The icons come with kitty
mkdir -p "$fonts/symbols-nerd"
ln -sf /usr/lib/kitty/fonts/SymbolsNerdFontMono-Regular.ttf "$fonts/symbols-nerd/"
fc-cache

step "Bash"
# Loads bash/bashrc, so no bash files are needed in the home folder
line='[ -r "$HOME/.config/bash/bashrc" ] && . "$HOME/.config/bash/bashrc"'
if ! grep -qxF "$line" /etc/bash.bashrc; then
	printf '\n%s\n' "$line" | sudo tee -a /etc/bash.bashrc >/dev/null
fi

# New users get default ones, which would override it. Edited ones are kept.
for file in .bashrc .bash_profile .bash_logout; do
	if cmp -s "/etc/skel/$file" "$HOME/$file"; then
		rm "$HOME/$file"
	fi
done

step "Neovim"
# The first start downloads the plugins
if [ ! -e "$HOME/.local/share/nvim/mason/bin/clangd" ]; then
	nvim --headless "+MasonInstall clangd" +qa
	echo
fi

step "Claude Code"
if [ ! -e "$HOME/.local/bin/claude" ]; then
	export CLAUDE_CONFIG_DIR=$config/claude PATH=$HOME/.local/bin:$PATH
	curl -fsSL https://claude.ai/install.sh | bash
fi

# Last, because it can interrupt the connection on a new machine
step "Network"
sudo systemctl enable systemd-timesyncd
if systemctl is-enabled --quiet NetworkManager 2>/dev/null; then
	echo "NetworkManager is in use, so the network was left alone."
else
	if [ ! -e /etc/iwd/main.conf ]; then
		sudo mkdir -p /etc/iwd
		printf '[General]\nEnableNetworkConfiguration=true\n' | sudo tee /etc/iwd/main.conf >/dev/null
	fi
	sudo systemctl enable iwd systemd-resolved
	if [ "$(readlink /etc/resolv.conf)" != /run/systemd/resolve/stub-resolv.conf ]; then
		sudo ln -sf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
	fi
fi

# Installed by hand at some point, but not in the list above
extra=$(comm -23 <(pacman -Qqe | sort) <(printf '%s\n' "${packages[@]}" | sort))
if [ -n "$extra" ]; then
	step "Installed but not in setup.sh"
	echo "$extra"
fi

if ! git config --global user.email >/dev/null; then
	step "Git needs your name and email"
	echo 'mkdir -p ~/.config/git && touch ~/.config/git/config'
	echo 'git config --global user.name "..."'
	echo 'git config --global user.email "..."'
fi

step "Done"
echo "On a new machine, restart, log in and run start-hyprland."
