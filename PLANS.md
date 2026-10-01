# Plan: replace Tetris launcher with ChatGPT Desktop

## Goal

Make Helium start normally without forcing X11, replace the Tetris rofi entry with ChatGPT Desktop, and remove the local Tetris launcher.

## Scope

- Update the Helium desktop entry.
- Update the rofi whitelist priority previously used by Tetris.
- Remove the Tetris desktop entry from this dotfiles repository.
- Attempt to remove the installed `tetris-tui` executable.

## Assumptions

- The installed ChatGPT Desktop package provides `/usr/share/applications/ChatGPT.desktop`.
- The rofi whitelist uses desktop IDs without the `.desktop` suffix.
- Removing the local Tetris desktop entry is enough to remove it from the launcher list managed by these dotfiles.

## Steps

1. Remove the X11 ozone flag from `applications/helium.desktop`.
2. Replace priority `40` in `.config/rofi/whitelist.tsv` with `ChatGPT Desktop` targeting `ChatGPT`.
3. Delete `applications/tetris.desktop`.
4. Remove the active symlink at `~/.local/share/applications/tetris.desktop`.
5. Attempt to delete `/usr/local/bin/tetris-tui`.

## Validation

- Search for remaining Tetris and X11 ozone references in launcher/config files.
- Validate relevant `.desktop` files when `desktop-file-validate` is available.
- Run `bin/rofi-whitelist` and verify ChatGPT Desktop appears with the expected icon.
- Check whether `tetris-tui` remains in `PATH`.

## Risks

- `/usr/local/bin/tetris-tui` may require an interactive root password and cannot be removed non-interactively from this session.

---

# Plan: switch keyboard layout with Left Shift + Left Alt

## Goal

Make Left Shift + Left Alt toggle the Hyprland keyboard layout between `latam` and `us`.

## Scope

- Update the XKB group-toggle option in Hyprland.
- Remove conflicting notification-only Hyprland bindings.
- Stop keyd from capturing Left Alt so XKB receives the shortcut.

## Assumptions

- The intended shortcut is the left-side physical combination, not AltGr + Shift.
- Accent macros previously activated through Left Alt can be retired because the active `latam` layout provides Spanish input directly.

## Steps

1. Use XKB's `grp:lalt_lshift_toggle` option.
2. Remove the four `bindl` mappings that only call the notification script.
3. Remove keyd's Left Alt layer binding.

## Validation

- Compile the configured XKB layout and options with `xkbcli`.
- Confirm no conflicting Left Alt/Shift binding or Left Alt keyd remap remains.

## Risks

- The `dia` keyd layer will no longer be reachable with Left Alt; it is intentionally superseded by the `latam` layout for Spanish characters.

---

# Plan: restore Alt accent macros

## Goal

Restore the known-good Left Alt accent macro behavior without restoring notification-only keyboard bindings.

## Scope

- Restore keyd's Left Alt `dia` layer.
- Restore Hyprland's previous single `us` layout settings.
- Keep the notification script unbound.

## Validation

- Confirm `leftalt = layer(dia)` is present in both the repository and active keyd configuration.
- Confirm Hyprland has no binding that invokes `toggle-kb.sh`.

---

# Plan: toggle keyboard layout with Super + Space

## Goal

Switch between `us` and `latam` using Super + Space without affecting the Left Alt accent macros.

## Scope

- Add the `latam` layout alongside `us`.
- Bind Super + Space directly to Hyprland's XKB layout switch command.

## Validation

- Compile the two-layout XKB configuration.
- Confirm the binding and Left Alt macro configuration coexist without a notification script binding.

---

# Plan: hide unused internal audio sources

## Goal

Keep the three wanted external audio inputs visible to applications while hiding the two unused internal microphone sources.

## Scope

- Add a WirePlumber 0.5 rule that disables only the internal stereo and digital microphone nodes.
- Include WirePlumber in the dotfiles installer.
- Document the available sources, the intended visible set, and how to revert the rule.

## Assumptions

- The wanted inputs are Unitek Y-247A, USB PnP Audio Device, and Logitech C270 webcam.
- Disabling the two internal input nodes is preferable to disabling the entire internal audio device, which would also affect headphones and HDMI.

## Steps

1. Add an exact-name `node.disabled` rule for the two internal microphone nodes.
2. Add the WirePlumber directory to the managed configuration directories.
3. Add an audio-source runbook.
4. Link the new config into the active user configuration and restart WirePlumber.

## Validation

- Verify the configuration file parses during a WirePlumber restart.
- Inspect `wpctl status` and confirm that the two internal sources are absent while the three wanted sources remain.
- Confirm the active config file is a symlink to this repository.

## Risks

- Restarting WirePlumber briefly interrupts audio routing and existing OBS audio streams; they should reconnect automatically.
