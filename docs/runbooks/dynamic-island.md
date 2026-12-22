# Dynamic Island V1

For the Desktop Shell layout, canonical launcher names, and shared recovery,
see [Desktop Shell](desktop-shell.md).

Start or reload:

```bash
quickshell kill --any-display --path ~/.config/quickshell/desktop-shell/island
~/.local/bin/desktop-island-toggle
```

Controls included: media, volume, brightness, Wi-Fi, Bluetooth, audio-output selection,
per-app mute, DND, swaync notification center, screenshot, lock, wlogout power menu, and
the `work` habit timer.

## Work timer

The main panel shows today's accumulated `work` time and a single action button:
Play runs `habit start work`, while Pause runs `habit stop`. The card refreshes once per
second and uses the same personal-os project and `uv` executable configured for Waybar.

The card never replaces another active habit. If one is active, it shows its name and
disables Play; stop or switch that habit from the CLI first.

SQLite remains the source of truth. A Google Sheets sync failure is non-fatal: the session
has already been saved locally, and the card displays `Saved locally; Google Sheets sync is
pending.` Re-authorize or retry synchronization from the personal-os project:

```bash
uv run habit sync google-sheets --authorize
```

If the tracker command itself reports an error, the card refreshes immediately so its
play/pause state remains SQLite-backed, then displays an error notice. Check the Island log
below and verify `habit status` from `~/Documents/01-Proyects/personal-os`.

## Navigation and shortcut

Open or collapse the island with `Super + \`` (the physical grave/backtick key, immediately
left of `1`). This works with both configured keyboard layouts.

Open or collapse the Soloist media drawer with `Super + Q`. It is a Quickshell
`PanelWindow` on the Wayland overlay layer, so it appears above normal Hyprland
windows rather than as a managed application window. `Super + Delete` exits
Hyprland.

Inside a Wi-Fi, Bluetooth, audio, or player submenu, `Escape` returns to the main island
panel. From the main panel, `Escape` collapses the island.

## Audio-device presentation

The audio panel keeps the neutral monochrome visual language while making device selection
read as a single deliberate control:

- Give the active device a slim accent rail and a small `Default` pill; leave inactive rows
  visually quiet and make the whole row selectable.
- Move each device volume into a compact secondary line with its percentage at the right,
  reserving the primary line for icon, name, and connection type.
- Add a short status line above the tabs: `Output · <active device>` or `Input · <active
  device>`, so the current route is clear before opening a list.
- Use distinct, muted icons for speakers, HDMI, USB, Bluetooth, and microphones; retain the
  monochrome accent only for the selected route.

USB, webcam, and Unitek devices receive a distinct icon through `notch-audio-helper`; all
selection and volume changes continue to use the same PipeWire commands.

Clicking the spectrum toggles playback for the current MPRIS player. The Apps tab uses the
same row design as devices: `Live` streams have an accent rail, while muted streams show a
`Muted` pill and can be restored by clicking their row.

The spectrum below the audio controls is a real 60 FPS PipeWire FFT visualizer, supplied by
CAVA. It reads the monitor of the default output across 28 bands; it is not an animation.
Its managed configuration is `.config/cava/dynamic-island.conf`.

Optional dependencies required for clipboard history, picker, regional screenshots, recording,
Pavucontrol, and Hyprlock:

```bash
yay -S --needed hyprlock cliphist hyprpicker pavucontrol slurp wf-recorder wl-clipboard
```

Run the package command in a terminal so `sudo` can request the local password. Reload the
island after installation.

Logs:

```bash
tail -n 80 "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/dotfiles-island.log"
tail -n 80 "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/dotfiles-island-actions.log"
```

## Spotify catalog

Playback uses the local Soloist service, while search, playlists, favourites,
and recommendations use the Spotify Web API. The latter needs a separate OAuth
token, which is refreshed by the `spotify-token-daemon.service` user unit.

When Soloist has just started, the Island activates the device and waits for
its first playback state before sending the selected URI. The first selection
therefore shows `Preparando Spotify…` briefly instead of requiring a dummy
track or a second click. If Soloist does not report ready within six seconds,
the Island reports the failure and leaves the queue unchanged.

After installing or updating these dotfiles, link the unit and reload the user
systemd configuration:

```bash
~/dotfiles/install.sh
systemctl --user daemon-reload
```

Open the music drawer and select **Autenticar Spotify** (or **Reconectar
Spotify** if the token fails). Approve the Spotify prompt in the browser within
three minutes. The drawer refreshes the catalog when authorization succeeds.
The helper also checks the Soloist Connect login and restarts the player if
its session failed to restore. If the catalog loads but playback fails, check
`soloist ctl status -D ~/dotfiles/experiments/soloist-qml/.soloist/live-data`.
The same operation can be started from the graphical session using:

```bash
~/.local/bin/spotify-reconnect
```

The refresh token is stored in the session keyring and the short-lived access
token is written with mode `0600` to `$XDG_RUNTIME_DIR/spotify-island-token.json`.
Enable its renewal after that one-time approval. The token is recreated
automatically on later logins:

```bash
systemctl --user enable --now spotify-token-daemon.service
```

To verify the catalog:

```bash
~/dotfiles/bin/soloist-island-diagnose
```

If the diagnostic reports a missing token after authorization, restart the unit
and inspect its journal:

```bash
systemctl --user restart spotify-token-daemon.service
journalctl --user -u spotify-token-daemon.service -e
```
