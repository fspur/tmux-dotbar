#!/usr/bin/env bash
# Opens an fzf popup to switch sessions, with the current session pre-selected.

current_session=$(tmux display-message -p '#S')

indexed_sessions=$(tmux list-sessions -F '#{session_id}|#{session_name}' | sort -t'$' -k2 -n | awk -F'|' '{printf "%d|%s\n", NR, $2}')

format_entry() {
  while IFS='|' read -r idx name; do
    printf '%s|%d: %s\n' "$name" "$idx" "$name"
  done
}

current_line=$(printf '%s\n' "$indexed_sessions" | awk -F'|' -v s="$current_session" '$2 == s')
other_lines=$(printf '%s\n' "$indexed_sessions" | awk -F'|' -v s="$current_session" '$2 != s')

{
  printf '%s\n' "$current_line" | format_entry
  printf '%s\n' "$other_lines" | format_entry
} | fzf --reverse --cycle +1 +0 \
        --delimiter='|' \
        --with-nth=2 \
        --header='Switch Session' | \
  cut -d'|' -f1 | xargs -I{} tmux switch-client -t {}
