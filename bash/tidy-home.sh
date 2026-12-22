#!/usr/bin/env bash
# Run once, with Claude closed. Moves the last dotfiles out of the home folder.
set -euo pipefail

etc=${ETC_BASHRC:-/etc/bash.bashrc}
new=$HOME/.config/claude
line='[ -r "$HOME/.config/bash/bashrc" ] && . "$HOME/.config/bash/bashrc"'

if pgrep -x claude >/dev/null; then
	echo "Claude is still running. Close it everywhere, then run this again." >&2
	exit 1
fi

if [ -e "$new" ]; then
	echo "$new already exists, so nothing was changed." >&2
	exit 1
fi

# Bash reads this file for every interactive shell
if ! grep -qxF "$line" "$etc"; then
	printf '\n%s\n' "$line" | sudo tee -a "$etc" >/dev/null
fi

mv "$HOME/.claude" "$new"
mv "$HOME/.claude.json" "$new/.claude.json"

# Claude notes the full path of its plugin folder in here
plugins=$new/plugins/known_marketplaces.json
if [ -e "$plugins" ]; then
	sed -i "s|$HOME/\.claude/|$new/|g" "$plugins"
fi

rm -f "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.inputrc"

echo "Done. Log out and back in."
ls -A "$HOME"
