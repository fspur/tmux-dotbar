#!/usr/bin/env bash
# Outputs git branch with color: green if clean, red if dirty.
# Usage: git_branch.sh [pane_current_path] [clean_color] [dirty_color]

path="${1:-$PWD}"
clean_color="${2:-#a3be8c}"
dirty_color="${3:-#f5c3bd}"

branch=$(git -C "$path" rev-parse --abbrev-ref HEAD 2>/dev/null) || exit 0
[ -z "$branch" ] && exit 0

branch_icon=$'\ue0a0'  #  U+E0A0 powerline branch

# Dirty if there are any staged, unstaged, or untracked changes
if git -C "$path" diff --quiet 2>/dev/null && \
   git -C "$path" diff --cached --quiet 2>/dev/null && \
   [ -z "$(git -C "$path" ls-files --others --exclude-standard 2>/dev/null)" ]; then
  echo "#[fg=${clean_color}]${branch_icon}$branch"
else
  echo "#[fg=${dirty_color}]${branch_icon}$branch"
fi
