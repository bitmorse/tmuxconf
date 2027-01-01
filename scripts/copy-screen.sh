#!/usr/bin/env bash
# Ctrl-b a: copy everything visible in a pane (wrapped lines re-joined).
# Usage: copy-screen.sh <pane> <client>
here="$(dirname "$(readlink -f "$0")")"
args=()   # tmux 3.2+: -w also sends it to the terminal's clipboard (OSC 52)
"$here/version-ge" 3.2 && args=(-w -t "$2")
tmux capture-pane -pJ -t "$1" | sed 's/[[:space:]]*$//' | tmux load-buffer "${args[@]}" - \
  && "$here/notify.sh" "$2" "Copied this screen"
