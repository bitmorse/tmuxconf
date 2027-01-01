#!/usr/bin/env bash
# Ctrl-b Q: menu of this session's windows; tap one to close it (asks y/n first).
set -u
client="$1"
args=()
while IFS=$'\t' read -r id idx name active; do
  name="${name//#/##}"; name="${name//\"/}"
  [ "${#name}" -gt 24 ] && name="${name:0:21}..."
  mark=""; [ "$active" = 1 ] && mark="  (this one)"
  key="$idx"; [ "$idx" -gt 9 ] && key=""
  args+=("✕ $idx: $name$mark" "$key" "confirm-before -p \"Close window $idx? Anything running in it stops. (y/n)\" \"kill-window -t $id\"")
done < <(tmux list-windows -t "$client" -F $'#{window_id}\t#{window_index}\t#{window_name}\t#{window_active}' 2>/dev/null \
         || tmux list-windows -F $'#{window_id}\t#{window_index}\t#{window_name}\t#{window_active}')
args+=("" "" "" "Cancel" "q" "")
tmux display-menu -c "$client" -T "#[align=centre] Close which window? " -x C -y C "${args[@]}"
