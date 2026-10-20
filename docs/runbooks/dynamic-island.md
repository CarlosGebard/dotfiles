# Dynamic Island V1

Start or reload:

```bash
quickshell kill --any-display --path ~/.config/quickshell/dotfiles-island
~/.local/bin/toggle-island
```

Controls included: media, volume, brightness, Wi-Fi, Bluetooth, audio-output selection,
per-app mute, DND, swaync notification center, screenshot, lock, and wlogout power menu.

## Navigation and shortcut

Open or collapse the island with `Super + \`` (the physical grave/backtick key, immediately
left of `1`). This works with both configured keyboard layouts.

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
