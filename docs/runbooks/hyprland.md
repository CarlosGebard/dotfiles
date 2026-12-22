# Hyprland Lua configuration

Hyprland 0.56 loads [`.config/hypr/hyprland.lua`](../../.config/hypr/hyprland.lua).
The old `hyprland.conf` remains in place only as a rollback reference and is
not the active default configuration.

## Validate and reload

From the graphical session, validate before reloading:

```sh
Hyprland --verify-config --config ~/.config/hypr/hyprland.lua
hyprctl reload
```

## Recovery

If the Lua configuration cannot be loaded, start Hyprland with the retained
legacy configuration for one session:

```sh
start-hyprland -- --config ~/.config/hypr/hyprland.conf
```

Fix the Lua file, validate it again, then restart or reload Hyprland.

## Display recovery

`Super + S` opens Display Center through `~/.local/bin/desktop-display-center`. It reads the connected outputs directly from
Hyprland before showing a profile, so it does not depend on a fixed connector
such as `DP-1` or `DP-2`.

Available profiles are laptop only, selected external only, extended, and
mirrored. Profiles use the selected output's preferred mode, except for the Xiaomi
Mi Monitor (serial 6638000013971), which selects an advertised 1440p mode near
60 Hz or falls back to 1080p near 60 Hz. If neither mode is advertised, the
profile returns an error before changing any output. Profiles move
normal workspaces to the primary display for that profile. Virtual tablet
outputs stay under their existing `Super + F7` / Sunshine workflows.
When a profile changes outputs, the backend reapplies the current Hyprpaper
wallpaper to every active monitor on a best-effort basis.

If Display Center cannot query Hyprland, close it with `Escape` and inspect:

```sh
~/.local/bin/screen-manager.sh status
```

