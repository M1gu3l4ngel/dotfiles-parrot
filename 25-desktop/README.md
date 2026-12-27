# 25-desktop

The graphical session: window manager, shortcuts, bars, compositor, launcher, notifications,
keyboard and the scripts behind the polybar modules. Everything uses the Monokai Soda palette, the
same values in every file.

Each folder holds `.config/<name>/`, which `install.sh` links in `~/.config/<name>/`.

| Folder | What it is | Reload |
|---|---|---|
| `bspwm/` | Window manager | `Super+Alt+R` |
| `sxhkd/` | Every keyboard shortcut ([README](../README.md#shortcuts)) | `Super+Escape` |
| `polybar/` | Status bars and workspaces | `Super+Alt+R`, or `~/.config/polybar/launch.sh` |
| `picom/` | Compositor, with the `glx` backend | On save |
| `rofi/` | Launcher (`Super+D`) and power menu | Next time it opens |
| `dunst/` | Notifications, bottom right | `dunstctl reload` |
| `gtk/` | Colors and settings of the GTK4 apps (Nautilus) | Close and reopen the app |
| `xkb/` | Keymap | `Super+Alt+R` |
| `scripts/` | polybar modules and the menus' scripts | With polybar |

What is in them:

- `bspwm/`: `bspwmrc` has the gaps, borders and rules, and starts the session (keymap, picom, dunst,
  polybar, sxhkd). `scripts/bspwm_resize` is what `Super+Alt+Arrows` call.
- `polybar/`: `current.ini` (status bars), `workspace.ini` (workspaces), `colors.ini` (active
  palette, with `colors_dark.ini` and `colors_light.ini` as variants) and `launch.sh`.
- `picom/`: shadows, transparency, blur and rounded corners.
- `rofi/`: the active theme is `themes/monokai-soda.rasi`.
- `gtk/`: its folder is `gtk-4.0`, and only `gtk.css` and `settings.ini` are linked: other apps keep
  their state there.
- `xkb/`: us and latam layouts (`Alt+Shift`) and the Caps Lock fix (`symbols/capsfix`).
- `scripts/`: the modules (network, VPN, target, anonymity, Firefox, power), `palette.sh`,
  `powermenu.sh` and `toggle_anonymity.sh`.

## What not to touch

- `interval = 0` in a polybar `custom/script` module: polybar runs it again with no pause and
  holds a CPU core.
- Nerd Font icons as literal characters: editing tools drop them. They live in the scripts as UTF-8
  escapes (`$'\xef\x8c\xa9'`), which is why polybar's icons are in `scripts/` and not in the `.ini`
  files.
- The keymap is loaded with `xkbcomp`, not `setxkbmap`: `setxkbmap` cannot load the custom
  `capsfix` symbol.
- Never reload with `kill`, `killall` or `pkill`: use the reloads in the table.

Colors, fonts and wallpaper: [docs/customization.md](../docs/customization.md).
