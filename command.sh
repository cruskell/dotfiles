#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

targets="local.bash vimrc tmux.conf"

# macOS-specific dotfiles
if [[ "$(uname -s)" == "Darwin" && -f macos/zshrc ]]; then
  targets+=" macos/zshrc"
fi

dest_of() {
  echo "$HOME/.$(basename "$1")"
}

_diff() {
  if [[ -n "$(which colordiff)" ]]; then
    colordiff -uN $@
  else
    diff -uN $@
  fi
  return 0
}

install() {
  local target
  local diff_to_apply=$(showdiff)
  if [[ -z "$diff_to_apply" ]]; then
    echo "No changes to apply."
    return 0
  fi
  echo "$diff_to_apply"
  echo
  echo -n "Are you sure you want to apply the above changes? (y/n): "
  local response
  read response
  if [[ $response != "y" ]]; then
    echo "Cancelled."
    return 0
  fi
  for target in $targets; do
    local dest=$(dest_of "$target")
    echo "Copy '$target' to '$dest'..."
    cp "$target" "$dest"
  done
  echo "Finished."
}

showdiff() {
  local target
  for target in $targets; do
    local dest=$(dest_of "$target")
    _diff "$dest" "$target"
  done
}

$@
