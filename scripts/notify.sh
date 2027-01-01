#!/usr/bin/env bash
# Show a short tmux message. Usage: notify.sh <client> <text>
# display-message -c is broken in tmux 3.2, so only use it from 3.3.
if "$(dirname "$(readlink -f "$0")")/version-ge" 3.3; then
  tmux display-message -c "$1" "$2"
else
  tmux display-message "$2"
fi
