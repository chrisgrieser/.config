#!/usr/bin/env zsh

# CONFIG
steam_dir="$HOME/Library/Application Support/Steam/steamapps/common/"
game_dir="$HOME/Library/Mobile Documents/com~apple~CloudDocs/Apps/Games/"

#-------------------------------------------------------------------------------

most_recent_icon=$(find "$steam_dir" -name "*.icns" -exec stat -f '%m %N' {} + |
	sort -rn | cut -d" " -f2- | head -n1)
if [[ ! -f "$most_recent_icon" ]]; then
	echo "No icon found."
	exit 1
fi
most_recent_game_shortcut=$(find "$game_dir" -name "*.app" -exec stat -f '%m %N' {} + |
	sort -rn | cut -d" " -f2- | head -n1)
if [[ ! -d "$most_recent_game_shortcut" ]]; then # `-d`, since `.app` are actually directories
	echo "No game shortcut found."
	exit 1
fi

#-------------------------------------------------------------------------------

# copy icon
osascript -e "tell application \"Finder\" to set the clipboard to (POSIX file \"$most_recent_icon\")"

# paste icon
open -R "$most_recent_game_shortcut" # reveal in Finder
sleep 0.1
osascript -e '
	tell application "System Events" 
		keystroke "i" using {command down}
		delay 0.1
		key code 48 # tab
		delay 0.1
		keystroke "v" using {command down}
	end tell
'
