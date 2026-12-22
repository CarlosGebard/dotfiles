# ADR 0002: Keep display policy in a queryable Hyprland backend

## Status

Accepted.

## Context

The former display shortcut presented fixed Rofi entries tied to a particular
connector name and fixed modes. The active configuration, fallback code, and
tablet documentation did not agree on the external connector name.

## Decision

`bin/screen-manager.sh` is now a JSON backend. It queries Hyprland for the
outputs that actually exist and applies named layouts only after resolving the
selected external output. The Quickshell Display Center is a presentation and
control surface for that contract; it does not embed monitor commands itself.

## Consequences

- `Super + S` no longer invokes Rofi for display management.
- The general Rofi application launcher remains unchanged.
- The UI can show the live output inventory and state before applying a layout.
- Full hardware validation still requires the active Wayland session and an
  external display.
