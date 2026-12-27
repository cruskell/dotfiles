# dotfiles

## Setup

```console
make install
```

On macOS, `macos/zshrc` is also installed to `~/.zshrc`.
Machine-local shell settings (PATH, environment variables, etc.) should go
in `~/.zshrc.local`, which `macos/zshrc` sources at the end.

Neovim (>= 0.10) no longer reads `~/.vimrc` automatically, so `make install`
symlinks `~/.config/nvim/init.vim` to `~/.vimrc`.
