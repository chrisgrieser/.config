#!/usr/bin/env zsh

# CONFIG
backup_file="$HOME/.config/browser-extensions/list-of-extensions.txt"

#───────────────────────────────────────────────────────────────────────────────

set -o errexit

mkdir -p "$(dirname "$backup_file")"

# shellcheck disable=2010
ls "$HOME/Library/Application Support/BraveSoftware/Brave-Browser/Default/Extensions/" |
	grep -v "Temp" |
	sed "s|^|https://chromewebstore.google.com/detail/|" \
		> "$backup_file"

echo "✅ List of browser extensions backup"
