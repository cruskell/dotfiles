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
  _link_nvim_config
  echo "Finished."
}

# Neovim >= 0.10 no longer reads ~/.vimrc automatically; it only reads
# $XDG_CONFIG_HOME/nvim/init.vim (or init.lua). Symlink it so the shared
# vimrc works with both vim and nvim.
_link_nvim_config() {
  if command -v nvim >/dev/null 2>&1; then
    local nvim_config="$HOME/.config/nvim/init.vim"
    mkdir -p "$(dirname "$nvim_config")"
    if [[ ! -e "$nvim_config" ]]; then
      echo "Link '$nvim_config' to '$HOME/.vimrc'..."
      ln -s "$HOME/.vimrc" "$nvim_config"
    fi
  fi
}

showdiff() {
  local target
  for target in $targets; do
    local dest=$(dest_of "$target")
    _diff "$dest" "$target"
  done
}

$@
