#!/usr/bin/env bash
# Option-w: ask, then close this pane, or the whole tab if it's the only pane.
# Usage: close-pane.sh <pane> <client> <number of panes in the tab>
what="this pane"; [ "$3" = 1 ] && what="this tab"
# "Yes" is first, so Enter closes
tmux display-menu -c "$2" -x C -y C -T "#[align=centre] Are you sure you want to close? " \
  "Yes, close $what" y "kill-pane -t $1" \
  "No" n ""
