#!/usr/bin/env bash
# Outputs the current session position as "index/total" (1-based).

current_session=$(tmux display-message -p '#S' 2>/dev/null)
sessions=$(tmux list-sessions -F '#{session_id}|#{session_name}' 2>/dev/null | sort -t'$' -k2 -n | cut -d'|' -f2)

total=0
index=0
i=1
while IFS= read -r session; do
  if [ "$session" = "$current_session" ]; then
    index=$i
  fi
  i=$((i + 1))
  total=$((i - 1))
done <<< "$sessions"

printf '%s/%s' "$index" "$total"
