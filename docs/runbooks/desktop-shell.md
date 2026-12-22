# Desktop Shell

The Quickshell desktop surfaces are centralized in
`~/.config/quickshell/desktop-shell/`:

- `island/` contains Dynamic Island and the Media Center drawer.
- `display-center/` contains monitor-profile controls.
- `logout-panel/` contains session actions.
- `wallpaper-manager/` contains the local wallpaper carousel.

Use the canonical launchers below. The older launcher names remain available
only for compatibility with local scripts.

| Surface | Launcher | Shortcut |
| --- | --- | --- |
| Dynamic Island | `~/.local/bin/desktop-island-toggle` | `Super + \`` |
| Media Center | `~/.local/bin/media-center` | `Super + Q` |
| Display Center | `~/.local/bin/desktop-display-center` | `Super + S` |
| Logout panel | `~/.local/bin/desktop-logout` | `Super + Escape` |
| Wallpaper Manager | `~/.local/bin/desktop-wallpaper` | `Super + W` |

## Wallpaper Manager

`Super + W` opens a local carousel for
`~/Documents/02-Resources/Pictures/Wallpapers-PC`. Use the left/right arrow
keys or drag through the cards, then press `Enter` or **Aplicar**. The selected
image is loaded through Hyprpaper on every active monitor; the image files and
the static Hyprpaper fallback configuration are not modified.


Press `R` to rescan the folder and `Escape` to close. If applying fails, check
that `hyprpaper` is running in the graphical Hyprland session.

## Reload and recovery

To reload the Island after changing it:

```sh
quickshell kill --any-display --path ~/.config/quickshell/desktop-shell/island
~/.local/bin/desktop-island
```

The Island logs to
`${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/dotfiles-island.log`. Display Center
and the logout panel start on demand through their canonical launchers.
