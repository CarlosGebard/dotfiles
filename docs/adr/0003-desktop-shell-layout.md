# ADR 0003: Group Quickshell components under Desktop Shell

## Status

Accepted.

## Context

The Dynamic Island, Display Center, and logout panel were independent
Quickshell configurations stored as unrelated top-level directories. Their
launchers used a mix of product-specific names, making the active desktop
surface difficult to discover and maintain.

## Decision

Store the active Quickshell configurations below
`.config/quickshell/desktop-shell/`, with one directory per independently
running `ShellRoot`: `island`, `display-center`, `logout-panel`, and
`wallpaper-manager`.

Use `desktop-*` launchers for desktop surfaces and `media-*` launchers for
the music surface. Keep the prior launcher names as thin wrappers during the
migration.

## Consequences

- Desktop-related sources and their entry points have a single discoverable
  root.
- Existing local scripts that call the old launcher names keep working.
- Direct `quickshell --path` invocations must use the new `desktop-shell/`
  paths.
- The Island remains the host for the Media Center; splitting its QML is a
  separate refactor and is not part of this structural migration.
- Wallpaper selection is handled by a small local backend, keeping current
  Hyprpaper IPC and filesystem validation out of QML.
