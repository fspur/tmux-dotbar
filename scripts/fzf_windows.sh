#!/usr/bin/env bash
# Outputs enriched window list for fzf popup, matching status bar naming.

ssh_icon='󰌘'

current_entry=""
other_entries=()

while IFS='|' read -r index name command title active; do

  # Resolve display name — mirror status bar ssh logic
  if [[ "$command" == "ssh" ]]; then
    host=$(echo "$title" | sed 's/^ssh //; s/ .*//; s/.*@//; s/:.*//')
    if echo "$host" | grep -qE '^[0-9.]+$|^[0-9]'; then host="$name"; fi
    label="${ssh_icon} ${host}"
  elif [[ "$title" =~ ^[a-zA-Z0-9._-]+@[a-zA-Z0-9._-]+: ]]; then
    host=$(echo "$title" | sed 's/.*@//; s/:.*//')
    label="${ssh_icon} ${host}"
  else
    label="$name"
  fi

  entry=$(printf '%s|%s: %s' "$index" "$index" "$label")

  if [[ "$active" == "1" ]]; then
    current_entry="$entry"
  else
    other_entries+=("$entry")
  fi
done < <(tmux list-windows -F '#{window_index}|#{window_name}|#{pane_current_command}|#{pane_title}|#{window_active}')

# Print current window first so fzf --reverse starts cursor on it
{ [ -n "$current_entry" ] && printf '%s\n' "$current_entry"; printf '%s\n' "${other_entries[@]}"; } | \
  fzf --reverse --cycle \
      --delimiter='|' \
      --with-nth=2 \
      --header='Jump to Window' | \
  cut -d'|' -f1 | xargs -I{} tmux select-window -t {}
