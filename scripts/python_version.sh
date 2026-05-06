#!/usr/bin/env bash
# Outputs current Python version for the given path, e.g.: py:3.11
# Detects active virtualenv/conda via a shell hook tmpfile (see below).
#
# Add ONE of the following to your shell rc to enable live venv detection:
#
#   zsh (~/.zshrc):
#     _tmux_dotbar_venv(){ [ -n "$TMUX" ] && printf '%s' "${VIRTUAL_ENV:-${CONDA_PREFIX:-}}" > "/tmp/tmux_dotbar_venv_$$"; }
#     precmd_functions+=(_tmux_dotbar_venv)
#
#   bash (~/.bashrc):
#     _tmux_dotbar_venv(){ [ -n "$TMUX" ] && printf '%s' "${VIRTUAL_ENV:-${CONDA_PREFIX:-}}" > "/tmp/tmux_dotbar_venv_$$"; }
#     PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND; }_tmux_dotbar_venv"
#
# Usage: python_version.sh [pane_current_path] [pane_pid]

path="${1:-$PWD}"
pid="${2:-}"

# ─── Active virtualenv / conda via shell hook tmpfile ────────────────────────
if [ -n "$pid" ]; then
  venv_file="/tmp/tmux_dotbar_venv_${pid}"
  if [ -f "$venv_file" ]; then
    venv_path=$(cat "$venv_file" 2>/dev/null | tr -d '[:space:]')
    if [ -n "$venv_path" ] && [ -f "$venv_path/bin/python3" ]; then
      ver=$("$venv_path/bin/python3" --version 2>/dev/null | awk '{print $2}')
      venv_name=$(basename "$venv_path")
      [ -n "$ver" ] && echo "(${venv_name})py:$ver" && exit 0
    fi
  fi
fi

# ─── Venv embedded in project directory (common conventions) ─────────────────
for venv_dir in ".venv" "venv" "env" ".env"; do
  if [ -f "$path/$venv_dir/bin/python3" ]; then
    ver=$("$path/$venv_dir/bin/python3" --version 2>/dev/null | awk '{print $2}')
    venv_name=$(basename "$path")
    [ -n "$ver" ] && echo "(${venv_name}) py:$ver" && exit 0
  fi
done

# Walk up from path looking for .python-version
dir="$path"
while [ "$dir" != "/" ]; do
  if [ -f "$dir/.python-version" ]; then
    ver=$(cat "$dir/.python-version" | tr -d '[:space:]')
    [ -n "$ver" ] && echo "py:$ver" && exit 0
  fi
  dir=$(dirname "$dir")
done

# pyenv
if command -v pyenv &>/dev/null; then
  ver=$(PYENV_DIR="$path" pyenv version-name 2>/dev/null | head -1)
  [ -n "$ver" ] && [ "$ver" != "system" ] && echo "py:$ver" && exit 0
fi

# mise / asdf (tool-versions)
for f in "$path/.tool-versions" "$HOME/.tool-versions"; do
  if [ -f "$f" ]; then
    ver=$(awk '/^python / {print $2; exit}' "$f")
    [ -n "$ver" ] && echo "py:$ver" && exit 0
  fi
done

# system python3 — show only major.minor
ver=$(python3 --version 2>/dev/null | awk '{print $2}')
[ -n "$ver" ] && echo "py:$ver"
