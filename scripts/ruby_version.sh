#!/usr/bin/env bash
# Outputs current Ruby version for the given path, e.g.: rb:3.2.2
# Shows (rbenv) prefix when rbenv is managing the version.
# Usage: ruby_version.sh [pane_current_path]

path="${1:-$PWD}"

# rbenv — check first so .ruby-version is attributed to rbenv when available
if command -v rbenv &>/dev/null; then
  ver=$(RBENV_DIR="$path" rbenv version-name 2>/dev/null)
  [ -n "$ver" ] && [ "$ver" != "system" ] && echo "(rbenv)rb:$ver" && exit 0
fi

# Walk up from path looking for .ruby-version (non-rbenv)
dir="$path"
while [ "$dir" != "/" ]; do
  if [ -f "$dir/.ruby-version" ]; then
    ver=$(cat "$dir/.ruby-version" | tr -d '[:space:]')
    [ -n "$ver" ] && echo "rb:$ver" && exit 0
  fi
  dir=$(dirname "$dir")
done

# mise / asdf (tool-versions)
for f in "$path/.tool-versions" "$HOME/.tool-versions"; do
  if [ -f "$f" ]; then
    ver=$(awk '/^ruby / {print $2; exit}' "$f")
    [ -n "$ver" ] && echo "rb:$ver" && exit 0
  fi
done

# system ruby
ver=$(ruby --version 2>/dev/null | awk '{print $2}' | cut -dp -f1)
[ -n "$ver" ] && echo "rb:$ver"
