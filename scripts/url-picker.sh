#!/usr/bin/env bash
# tmux URL picker, bound to Ctrl-b u in ~/.tmux.conf.
#   menu <pane> <client>  list URLs in the pane (wrapped lines re-joined)
#   pick <n> <client>     copy URL n and show it in a popup
#   show <n>              (runs inside the popup) print URL n
set -u
self="$(readlink -f "$0")"
# URLs can contain login tokens, so keep the list in a private directory, not /tmp
umask 077
dir="$HOME/.cache/tmuxconf"
mkdir -p "$dir" && chmod 700 "$dir" || exit 1
state="$dir/urls"

case "${1:-}" in
menu)
  pane="$2"; client="$3"
  # -J joins soft-wrapped lines, so long URLs come back whole
  tmux capture-pane -J -p -S -1000 -t "$pane" \
    | grep -oE 'https?://[^][:space:]"<>`'"'"'|\\^{}]+' \
    | sed -E 's/[.,;:!?)]+$//' \
    | tac | awk '!seen[$0]++' | head -n 20 > "$state"
  if [ ! -s "$state" ]; then
    "$(dirname "$self")/notify.sh" "$client" "No URLs found in this pane"
    exit 0
  fi
  keys=(1 2 3 4 5 6 7 8 9 0 a b c d e f g h i j)
  args=(); n=0
  while IFS= read -r url; do
    label="${url#http://}"; label="${label#https://}"
    [ "${#label}" -gt 40 ] && label="${label:0:37}..."
    label="${label//#/##}"
    n=$((n + 1))
    args+=("$label" "${keys[n-1]}" "run-shell -b \"'$self' pick $n '$client'\"")
  done < "$state"
  tmux display-menu -c "$client" -T "#[align=centre] URLs (newest first) " -x C -y C "${args[@]}"
  ;;
pick)
  n="$2"; client="$3"
  url="$(sed -n "${n}p" "$state")"
  [ -n "$url" ] || exit 0
  here="$(dirname "$self")"
  if "$here/version-ge" 3.2; then   # -w also sends it to the terminal's clipboard (OSC 52)
    tmux set-buffer -w -t "$client" -- "$url"
  else
    tmux set-buffer -- "$url"
  fi
  if "$here/version-ge" 3.3; then
    tmux display-popup -c "$client" -w 100% -h 60% -T " URL " -E "'$self' show $n"
  elif "$here/version-ge" 3.2; then
    tmux display-popup -c "$client" -w 100% -h 60% -E "'$self' show $n"
  else
    tmux new-window -n url "'$self' show $n"
  fi
  ;;
show)
  url="$(sed -n "${2}p" "$state")"
  # Printed as an OSC 8 hyperlink so it stays one link even when wrapped
  printf '\e]8;;%s\e\\%s\e]8;;\e\\\n\n' "$url" "$url"
  printf 'Tap the link to open it. Also copied inside tmux (and to your\nclipboard, if your terminal app allows it; ServerCat does not).\n'
  printf 'Paste inside tmux with Ctrl-b ].  Press any key to close.'
  read -rsn1
  ;;
*)
  echo "usage: $0 menu <pane> <client> | pick <n> <client> | show <n>" >&2; exit 1
  ;;
esac
