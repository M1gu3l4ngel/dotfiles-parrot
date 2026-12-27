# 20-terminal

kitty, the default terminal (`Super+Enter`).

`install.sh` links the whole `kitty/.config/kitty/` folder as `~/.config/kitty/`:

- `kitty.conf`: the font (CaskaydiaCove Nerd Font 12), the window and tab shortcuts, and zsh as the
  shell.
- `color.ini`: the Monokai Soda palette, the same as Windows Terminal. `kitty.conf` includes it
  first, so a value set again there wins.

The shortcuts are listed in the
[README](../README.md#shortcuts).

## Reload

Inside kitty: `Ctrl+Shift+F5`.
