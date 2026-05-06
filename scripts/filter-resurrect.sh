#!/usr/bin/env bash
# Removes tmux-cssh sessions from the tmux-resurrect save file after each save.
# This prevents cluster-ssh sessions from being restored on tmux restart.
#
# Add to tmux.conf:
#   set -g @resurrect-hook-post-save 'path/to/filter-resurrect.sh'

RESURRECT_DIR="${HOME}/.tmux/resurrect"
# Fall back to XDG location used by newer tmux-resurrect versions
[ ! -d "$RESURRECT_DIR" ] && RESURRECT_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect"

LAST_LINK="${RESURRECT_DIR}/last"
[ ! -L "$LAST_LINK" ] && exit 0

# Resolve symlink — tmux-resurrect uses relative targets, so resolve from within the dir
SAVE_FILE="${RESURRECT_DIR}/$(cd "$RESURRECT_DIR" && readlink last)"
[ ! -f "$SAVE_FILE" ] && exit 0

# Strip pane/window/session lines where session name (field 2) starts with "tmux-cssh"
awk -F'\t' '!/^(pane|window|session)\t/ || $2 !~ /^tmux-cssh/' \
    "$SAVE_FILE" > "${SAVE_FILE}.tmp" \
  && mv "${SAVE_FILE}.tmp" "$SAVE_FILE"
