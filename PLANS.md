## Hyprland Lua migration and Quickshell logout panel

Goal: migrate the active Hyprland configuration to Lua while retaining its
behavior and using the compact Quickshell logout panel.

Scope:
- Keep the four existing session actions.
- Translate the complete Hyprland configuration to `hyprland.lua`.
- Keep monitor, environment, startup, animation, binding, and window-rule
  behavior unchanged.
- Route the logout actions to the Quickshell panel and retain the old `.conf`
  file as a rollback reference.

Assumptions:
- Hyprland 0.56.2 uses Lua as its default configuration format.
- The current Quickshell installation supports `PanelWindow`, `Process`, and
  IPC handlers as used by the existing Dynamic Island.

Steps:
1. Translate monitor, environment, startup, visual, input, and animation
   settings to the official Lua API.
2. Translate every active keybind and window rule to the Lua dispatcher API.
3. Keep the Quickshell panel as the active logout target and document
   validation and rollback.

Validation:
- Parse the Lua source and run Hyprland's Lua configuration validator.
- Lint the QML and validate the shell launcher.
- Confirm that both active launch paths invoke the new launcher.

Risks:
- A syntax error early in the Lua entrypoint can prevent keybind registration;
  use the retained `.conf` file with `--config` for recovery.

## Display fallback and mode validation

Goal: restore the internal display and consolidate workspaces automatically
when the external `DP-2` output disconnects.

Scope:
- Handle `monitor.removed` natively in the active Hyprland Lua configuration.
- Keep the screen-manager's resolution choices while rejecting unsupported
  modes before the internal display is disabled.

Validation:
- Validate the Lua configuration and shell script syntax.
- Verify the main profile moves normal workspaces to `eDP-1`.
- Verify disconnect recovery with `DP-2` connected when hardware is available.

Risks:
- Physical disconnect testing requires the external monitor to be present.

## Display Center aligned with Dynamic Island

Goal: replace the `Super + S` Rofi-based screen selector with a Quickshell
Display Center that reports the real Hyprland outputs and applies safe,
understandable display profiles.

Scope:
- Show connected, disconnected, internal, external, and virtual outputs from
  `hyprctl -j monitors all`.
- Present the active layout and a clear preview of the output(s) affected by
  each profile.
- Preserve the existing laptop-only, external-only, extended, mirrored, and
  tablet workflows, but resolve output names and supported modes dynamically.
- Remove Rofi only from the screen-management path; the application launcher
  remains out of scope unless requested separately.

Assumptions:
- Quickshell 0.3.2 remains the active shell and its IPC pattern continues to
  be the integration point for `Super + S`.
- A real Hyprland session with an external output will be available for the
  final hardware checks.

Steps:
1. Repair and test the display backend first: use one source of truth for
   output discovery, avoid fixed `DP-2` assumptions, validate every selected
   mode, and define safe workspace recovery on any external-output removal.
2. Add a small machine-readable backend contract for current outputs, available
   modes, active layout, and apply results; make the existing Rofi frontend
   optional during the transition.
3. Create a dedicated Quickshell Display Center using the Island's overlay,
   focus, dismissal, animation, and IPC conventions; open it via `Super + S`.
4. Replace the shortcut target and remove Rofi only from `screen-manager`;
   retain the application launcher binding and document the new recovery path.
5. Exercise each profile with the actual dock/display connected and verify
   workspace migration, disconnect recovery, and tablet isolation.

Validation:
- `bash -n` and, where available, `shellcheck` for the backend and launcher.
- `Hyprland --verify-config --config ~/.config/hypr/hyprland.lua`.
- `qmllint` / `qmlformat` on the Display Center QML, then `quickshell` runtime
  logs after reload.
- In the active session, capture `hyprctl -j monitors all` before and after
  laptop-only, external-only, extend, mirror, tablet, and physical-disconnect
  scenarios.

Risks:
- A live display change cannot be fully validated from this non-graphical
  shell because `hyprctl` cannot reach an active instance.
- Mirroring inherits the source display's rendered resolution; differing aspect
  ratios may stretch the result, which is Hyprland's documented behavior.

## Dynamic Island work tracker

Goal: expose the existing `habit start work` / `habit stop` flow in the
Quickshell Dynamic Island, with a single play/pause control and the total
tracked today.

Scope:
- Read `habit status` and `habit today work` from the existing personal-os CLI.
- Start or stop only the `work` habit from the main Island panel.
- Surface local command failures and non-fatal Google Sheets sync warnings.
- Reduce Waybar's work state to a white activity dot and remove its Island launcher.

Assumptions:
- SQLite in personal-os remains the source of truth.
- A non-work active habit must not be stopped or replaced by this control.
- Google Sheets sync is best-effort: its failure does not invalidate a locally
  recorded work session.

Steps:
1. Add QML state and processes for querying and toggling the work session.
2. Add a compact main-panel work card with a play/pause action and status text.
3. Document the control and its error recovery path in the Dynamic Island runbook.
4. Simplify the adjacent Waybar indicator without changing tracker state.

Validation:
- Format the QML with `qmlformat`.
- Exercise start, stop, an active non-work habit, and a Google warning where
  possible, verifying the CLI state after each action.
- Reload Quickshell and inspect its runtime log for QML errors.
- Validate the Waybar JSON and the active/inactive indicator output.

Risks:
- The UI depends on the absolute personal-os and uv paths already used by
  Waybar. If either moves, the card reports the command failure and the tracker
  itself remains unaffected.

## Dynamic Island connectivity polling and Bluetooth discovery

Goal: reduce unnecessary NetworkManager and Blueman activity while making a
Bluetooth discovery request finish automatically after 10 seconds.

Scope:
- Poll only lightweight Wi-Fi and Bluetooth summaries while the Island is idle.
- Fetch detailed network/device lists only when their corresponding panel is
  opened or explicitly refreshed.
- Do not begin Bluetooth discovery merely by opening its panel.
- End an explicit Bluetooth discovery after 10 seconds and prevent it from
  restarting itself.

Validation:
- Run `python -m py_compile` for both helpers, `qmllint` for the Island, and
  `git diff --check`.
- Reload the Island and confirm that the Bluetooth label returns from
  `Buscando…` to `Buscar dispositivos` after 10 seconds.
- Sample NetworkManager, Blueman, and Quickshell CPU after the reload.

Risks:
- The compact summaries may take up to 15 seconds to reflect an external
  connectivity change while their detail panels remain closed.

## Soloist QML connectivity prototype

Goal: provide an isolated Qt/QML proof of concept that discovers a local
Spotify Soloist WebSocket endpoint, displays its state, and sends basic
playback commands.

Scope:
- Add a standalone project under `experiments/soloist-qml/`.
- Use Qt 6 Quick and Qt WebSockets; do not modify the active desktop shell.
- Document how to run Soloist locally and pass its data directory to the demo.

Assumptions:
- Spotify Soloist is installed separately and started by the user with its
  WebSocket API bound to `127.0.0.1`.
- The user's Soloist API key remains in their environment and is never stored
  by this repository.

Steps:
1. Create a small C++ QObject bridge that reads Soloist's endpoint files,
   consumes playback events, and sends JSON commands.
2. Add a QML now-playing surface with connect, play/pause, skip, seek, and
   volume controls.
3. Add CMake and a concise run guide, including the required loopback binding.
4. Configure/build the project if the local Qt WebSockets development module is
   available; otherwise record the exact missing prerequisite.

Validation:
- Configure and build with CMake.
- Run static QML validation where available.
- If Soloist is not installed/configured, verify the app's explicit
  disconnected/error state rather than fabricating a playback test.

Risks:
- Soloist's local WebSocket API intentionally has no client authentication;
  exposing it beyond loopback would let other network clients control playback.

## Soloist Island mobile layout

Goal: make the live Quickshell Soloist drawer read as a phone-like player by
removing its left sidebar and placing the spectrum visualizer at the bottom.

Scope:
- Change only `.config/quickshell/dotfiles-island/shell.qml`.
- Preserve every Soloist data source, command, search flow, and tab.
- Replace sidebar access with a compact bottom navigation row.
- Use the larger bottom now-playing dock to open a full-song view with seek,
  previous, next, and playback controls.
- Keep the rounded drawer frame in full-song mode, tint its backdrop from the
  current cover, animate interactive controls, and synchronize elapsed time
  from Soloist position events.
- Anchor the drawer above Waybar and support a persistent compact mini-player
  that can be hidden with its own control or the existing `Super + Q` toggle.

Validation:
- Run `qmllint` and `git diff --check` on the modified QML source.

Risks:
- This overlay runs inside the active Wayland session, so final visual
  verification requires reloading Quickshell in the user session.

## Soloist local-library source

Goal: add MPD-backed local music to the existing Soloist Island without
changing Spotify/Soloist playback behavior.

Scope:
- Add an MPD user configuration for `~/Music` and document setup/recovery.
- Add a dependency-free local bridge for state, search, library browsing,
  queue, and transport commands.
- Extend the existing Quickshell drawer with a Local source and reuse its
  now-playing controls.

Non-goals:
- Do not import local files into Spotify or alter Soloist's WebSocket API.
- Do not enable or start services from this sandbox.

Validation:
- Syntax-check the bridge and QML, then run `git diff --check`.
- In the desktop session, start MPD, update its database, and test transport,
  seek, queue, search, and cover discovery through the drawer.

Risks:
- The MPD socket is unavailable from this sandbox, so live playback validation
  must happen in the user Wayland/systemd session.

## Soloist local cover discovery

Goal: show album artwork for local tracks without reorganising the existing
music library.

## Spotify playback warm-up

Goal: make the first Spotify selection reliable while Soloist is still
initialising, without adding a dummy track or changing the user's queue.

Scope:
- Activate and request state when the local Soloist WebSocket opens.
- Keep a selected Spotify URI pending until the player reports a usable state,
  then send it once and surface progress or failure in the Island.
- Preserve local MPD controls and every existing catalog request.

Assumptions:
- Soloist exposes `activate`, `get_state`, and `play` through its loopback
  WebSocket, and emits `playback_state`, `track_changed`, or `error` events.

Steps:
1. Add explicit readiness, pending-play, retry, success, and error state to
   the Island's Soloist bridge.
2. Route Spotify track and playlist actions through that bridge rather than
   issuing an unobserved `play` command.
3. Document the automatic warm-up and validate QML plus the live Soloist
   command path.

Validation:
- Run `qmllint`, `git diff --check`, and inspect the active Island log.
- Confirm with `soloist ctl` that the same URI reaches `buffering` or
  `playing` from an initially paused device.

Risks:
- Soloist startup can be slow or unavailable; the UI must time out with a
  meaningful message instead of leaving the click silent.

Scope:
- Extend the local MPD bridge to find external artwork beside audio or in an
  `Artwork` directory, regardless of filename casing.
- Extract embedded album art with the installed `ffmpeg` only when no external
  image exists, caching the result under the user's cache directory.
- Document the lookup order and cache recovery.

Assumptions:
- Quickshell can render the generated local `file://` PNG URI.
- `ffmpeg` remains available on the desktop, as it is installed now.

Steps:
1. Add ordered external-art discovery and a safe, source-versioned image cache
   to `bin/soloist-local`.
2. Update the local-music runbook with the new lookup order and cache reset.
3. Syntax-check the bridge and exercise both external and embedded-art paths
   with temporary fixtures.

Validation:
- Run Python compilation and `git diff --check`.
- Verify an existing `Artwork/cover.jpg` resolves to a file URI.
- Generate a temporary audio file with attached artwork and verify extraction,
  cache reuse, and a valid file URI.

Risks:
- First display of a track that only has embedded art may take a short moment
  while `ffmpeg` extracts its cover; later displays use the cache.

## Dynamic-island Soloist player

Goal: evolve the Soloist QML prototype into a right-edge, animated player drawer
whose visual language matches the existing Quickshell Dynamic Island and which
can control Soloist, inspect its queue, and browse/filter the user's playlists.

Scope:
- Keep the app standalone in `experiments/soloist-qml/`; do not alter the live
  Quickshell island or its shortcuts.
- Reuse the island's monochrome palette, compact rows, rounded surfaces, and
  short `OutCubic` transitions.
- Add controls for playback, seek, volume, shuffle, repeat, active device,
  queue, and playing a selected playlist.
- Add Spotify Web API playlist loading through a short-lived OAuth access token
  supplied at runtime, plus client-side playlist filtering.

Assumptions:
- A right-side drawer is the intended meaning of opening from the screen side.
- Soloist continues to own streaming, login, and audio output.
- The user will provide a Spotify Web API OAuth token through an environment
  variable; the existing Soloist API key cannot access playlist data.

Steps:
1. Add a local Web API client and a small playlist model that never persists a
   token and reports authorization failures in the UI.
2. Extend the Soloist bridge with queue, shuffle, repeat, activate/deactivate,
   and playlist playback commands.
3. Replace the demo surface with an animated right-edge player drawer and
   island-derived visual primitives.
4. Document the Web API token requirement and validate the app against the
   active local Soloist instance.

Validation:
- Run `qmllint`, CMake configure/build, and `git diff --check`.
- Confirm Soloist state/queue commands against the local WebSocket.
- With `SPOTIFY_ACCESS_TOKEN` available, fetch and filter playlists; otherwise
  verify the explicit authorization-required state.

## Soloist lyrics integration

Goal: show lyrics for the active Soloist track in the island, highlighting the
current line when timestamped lyrics are available.

Scope:
- Query LRCLIB by the track metadata supplied by Soloist.
- Keep lyric data in memory only; no new credential or persisted cache.
- Gracefully present unsynchronised lyrics and a clear unavailable state.

Assumptions:
- LRCLIB is reachable and may not contain every track.
- Soloist supplies the current track duration and playback position.

Steps:
1. Capture album, duration and position from Soloist playback events.
2. Fetch and parse LRC timestamps whenever the track changes.
3. Replace the lyrics placeholder with a scrollable, highlighted lyrics view.

Validation:
- Run `qmllint` and `git diff --check`.
- Verify a live Soloist track produces either synchronised, plain, or explicit
  unavailable lyrics without affecting playback.

Risks:
- Lyrics availability and timing quality depend on the external catalog.

## Media Center visual consolidation

Goal: make the Quickshell Media Center read as one deliberate, full-height
application while retaining its Spotify, Soloist, and MPD behaviour.

Scope:
- Keep the existing navigation, search, playback, library, and local-music
  actions unchanged.
- Increase the usable full-player width where display space permits, without
  covering the centered Dynamic Island.
- Establish one spacing, type, row, artwork, and control scale for the home,
  library, and now-playing surfaces.
- Keep the compact player in the upper-right corner.

Steps:
1. Normalize the drawer geometry, outer padding, search field, and source
   switch dimensions.
2. Align the home artist strip and track list to the same visual grid used by
   the library rows.
3. Rebalance the bottom now-playing dock and navigation so they remain
   distinct, readable, and reachable at full height.
4. Keep the now-playing source independent from browsing, add the existing
   CAVA stream to the viewer, and render track artists in both libraries.

Validation:
- Run `qmllint` for the Island QML and `git diff --check`.
- Reload Quickshell in the graphical session and inspect full, compact, home,
  local-library, and now-playing states.

Risks:
- Available drawer width depends on the screen width and the Dynamic Island
  clearance; it must clamp rather than overlap on narrow displays.

## Spotify reconnection recovery

Goal: recover the Spotify catalog automatically after login where possible, and
provide one contextual UI action for the mandatory interactive reauthorization.

Scope:
- Retry the token daemon when the session keyring is not ready at boot.
- Add a launcher that performs Spotify's browser authorization once, restarts
  the daemon, and returns control to the Media Center.
- Show a `Reconectar Spotify` action only while the catalog token is invalid.

Non-goals:
- Do not expose, copy, or regenerate Soloist's developer API key.
- Do not alter local MPD playback.

Validation:
- Syntax-check shell and Python helpers, QML-lint the Island, and run
  `git diff --check`.
- Verify an invalid token shows the action and a successful authorization makes
  a Spotify search return HTTP 200.

## Dynamic Island Bluetooth discovery

Goal: make newly discoverable Bluetooth devices appear reliably in the Dynamic
Island while its Bluetooth panel is open.

Scope:
- Keep a live BlueZ discovery client for up to 20 seconds after an explicit
  search, renewing its bounded scan session as needed.
- Refresh the device list during discovery and stop discovery when leaving it.
- Do not change pairing or connection behavior.

Assumptions:
- `bluetoothctl scan on` is the supported BlueZ discovery command already used
  by `notch-bt-helper`.

Steps:
1. Track discovery state in the Quickshell panel.
2. Poll the existing status helper while discovery is active.
3. Start discovery when opening or refreshing the panel and stop it on close.

Validation:
- Format and lint the QML.
- Inspect the diff and confirm the helper remains the sole BlueZ command path.

Risks:
- Live radio discovery cannot be exercised from the sandbox because it has no
  access to the desktop D-Bus session; validate it from the running session.

## Dynamic Island accent themes and hover motion

Goal: add an in-memory accent selector with Spotify green as the default, plus
blue and white options, and make the primary Island controls feel responsive
with restrained hover scale animations.

Scope:
- Add palette state and a compact three-swatch selector to the main Island.
- Apply a 1.02 hover scale to the primary interactive cards and sliders.
- Preserve current command behavior and the neutral dark base surface.

Assumptions:
- Theme selection is session-only; no persistent configuration is required.

Steps:
1. Centralize the three accent variants in the root palette properties.
2. Add a palette button and selector overlay in the main panel.
3. Add hover tracking and short scale transitions to the main controls.
4. Extend the same motion treatment to selectable rows and controls in every
   Island submenu.

Validation:
- Run `git diff --check` and inspect the active Quickshell reload log.
- Verify all three palettes and hover motion interactively.

Risks:
- Scaling must stay small enough to avoid clipping in the compact panel.

## Soloist home and library views

Goal: add a personal Home view with Spotify affinity data and a browsable
Liked Songs library, while retaining the compact Soloist player.

Scope:
- Fetch top artists, top tracks and recently played tracks from Spotify.
- Add sidebar destinations for Home and Liked Songs.
- Change the Soloist launcher from `Super + M` to `Super + Q` after checking
  the binding is unassigned.

Assumptions:
- The user will approve `user-top-read` and `user-read-recently-played` during
  the existing PKCE authorization flow.

Validation:
- Run `qmllint` and `git diff --check`.
- Confirm the new API endpoints return 200 after authorization.
- Confirm `Super + Q` opens the drawer and no active binding conflicts.

Risks:
- Top items are Spotify affinity rankings, not play counts or listening time.

Risks:
- A Spotify Web API access token expires and playlist browsing must gracefully
  request a fresh one until a PKCE refresh-token flow is added.
- The right-edge placement is compositor-dependent on Wayland; the drawer
  animation itself remains QML-local.

## Spotify catalog token persistence

Goal: refresh the Spotify Web API token automatically after each graphical
login so the Soloist Island catalog remains available.

Scope:
- Add a user systemd unit that runs the existing token daemon in
  refresh-only mode.
- Install only that unit so unrelated local systemd configuration is preserved,
  and document the one-time authorization flow.
- Keep playback and the existing OAuth storage locations unchanged.

Assumptions:
- The initial interactive OAuth approval is completed once from the graphical
  session and its refresh token is available through the user keyring.

Steps:
1. Make the token daemon exit with a clear message rather than opening a
   browser when a refresh-only service has not been authorized yet.
2. Add and enable a user unit that starts after the graphical session.
3. Document install, initial authorization, diagnosis, and recovery.

Validation:
- Check shell and Python syntax, verify the unit definition, and run
  `git diff --check`.

Risks:
- If the desktop keyring is unavailable at login, the unit will stop and the
  catalog will require a manual unit restart after the keyring becomes ready.

## Soloist local folder collections

Goal: confine local-library browsing to the Playlists destination and let each
music folder behave as a playable local collection.

Scope:
- Show the Local/Spotify selector only in the Playlists destination.
- List MPD library folders, open their tracks, and play a complete folder as
  the temporary MPD queue.
- Keep the current source's playback controls available while other Spotify
  destinations are browsed.

Non-goals:
- Do not create persistent MPD playlist files or alter music on disk.
- Do not change Spotify library, queue, or playback APIs.

Steps:
1. Add safe folder-list, folder-track, and play-folder commands to the local
   bridge, validating all relative MPD paths.
2. Add Library-only collection state, breadcrumb navigation, and a play-all
   action to the QML drawer.
3. Ensure Spotify destinations remain browsable while a local track is the
   active player source, then document the folder-collection behavior.
4. When a local track is selected, build a shuffled MPD queue from its parent
   folder while keeping that selected track first.

Validation:
- Compile the Python bridge and test folder records and path rejection without
  an MPD socket.
- Run QML syntax tooling where available and `git diff --check`.

Risks:
- Playing a folder replaces the current MPD queue; Spotify's queue is not
  affected.

## Windows-to-Arch Moonlight link

Goal: use the dedicated Ethernet link between the Windows gaming PC and Arch
as a low-latency Sunshine/Moonlight transport.

Scope:
- Install Moonlight Qt on Arch and keep its traffic on the isolated
  `10.42.0.0/30` link.
- Configure Sunshine and its Windows firewall permissions on the gaming PC.
- Begin with a conservative 1080p60 H.264 profile suited to the measured
  100 Mb/s Ethernet link.

Non-goals:
- Do not alter the Wi-Fi default route, enable internet sharing, or replace
  the existing Sunshine tablet workflow on Arch.
- Do not modify Thunderbolt configuration.

Validation:
- Confirm the link stays at `10.42.0.1 <-> 10.42.0.2` and has sustained TCP
  capacity before pairing.
- Pair Moonlight directly to `10.42.0.2`, launch the Windows desktop, and
  verify video, audio, input, and stream statistics.

Risks:
- The 100 Mb/s adapter needs a bitrate ceiling below link capacity to avoid
  queueing and latency spikes.

## Desktop shell component migration

Goal: centralize the active Quickshell desktop components and their launchers
under stable, domain-oriented names without changing their runtime behavior.

Scope:
- Move the Island, Display Center, and logout-panel Quickshell sources beneath
  one `desktop-shell/` configuration root.
- Add canonical `desktop-*` and `media-*` launchers, retaining the existing
  launcher names as compatibility wrappers.
- Point Hyprland, Waybar, and the runbooks at the canonical launchers.

Assumptions:
- The current Quickshell components continue to run as separate configuration
  roots, because each owns an independent `ShellRoot` and IPC target.

Steps:
1. Move the three Quickshell roots below `desktop-shell/` without changing
   their QML behavior or IPC targets.
2. Move launcher implementations to canonical names and leave old names as
   thin `exec` wrappers.
3. Update active bindings, documentation, and the bin inventory.

Validation:
- Run `bash -n` for all changed launchers and `qmllint` when it is available.
- Search for stale active Quickshell configuration paths and run
  `git diff --check`.

Risks:
- A locally hard-coded invocation of an old launcher remains supported, but a
  direct invocation of an old Quickshell source path must be updated to its new
  `desktop-shell/` path.

## Desktop Shell wallpaper carousel

Goal: add a `Super + W` wallpaper picker that previews images from the user's
Wallpapers-PC folder in a carousel and applies the selected image through
Hyprpaper.

Scope:
- Add a standalone Quickshell Wallpaper Manager under `desktop-shell/`.
- Add a dependency-free backend for image discovery and Hyprpaper IPC.
- Bind `Super + W` in the active Hyprland Lua configuration and document use
  and recovery.

Non-goals:
- Do not copy, rename, or modify wallpaper images.
- Do not replace Hyprpaper or edit its static fallback configuration on every
  selection.

Assumptions:
- Hyprpaper is already started by Hyprland and exposes its current `wallpaper`
  IPC command.

Steps:
1. Add a JSON backend that lists supported image files in the requested
   directory and applies a validated selection to active Hyprland monitors.
2. Add the wallpaper carousel with keyboard, mouse, Escape, and IPC control.
3. Add the launcher, keybinding, and Desktop Shell runbook entry.

Validation:
- Compile the backend, verify its list output against the real wallpaper
  directory, and test rejected paths without changing a wallpaper.
- Run QML and Hyprland configuration validation plus `git diff --check`.

Risks:
- Applying a wallpaper requires an active Hyprland/Hyprpaper session, which
  cannot be fully exercised from a non-graphical shell.

## Wallpaper-derived Desktop Shell theme

Goal: derive a readable accent palette from each selected wallpaper and apply
it consistently to Desktop Shell surfaces.

Scope:
- Derive and cache a palette locally when Wallpaper Manager applies an image.
- Add a shared QML theme provider that refreshes the Island, Media Center,
  Display Center, logout panel, and Wallpaper Manager without a restart.
- Replace each component's structural surface, accent, border, and text colors
  while retaining semantic warning and destructive-action colors.

Non-goals:
- Do not alter third-party application themes, GTK/Qt themes, or wallpaper
  image files.
- Do not add a Python image dependency; use the installed ImageMagick binary.

Assumptions:
- ImageMagick's `magick` command remains installed and can reduce a wallpaper
  to a small color histogram.

Steps:
1. Extend the wallpaper backend with dominant-color extraction, accessible
   contrast-safe palette derivation, and an atomic cache file.
2. Add a shared polling QML theme provider backed by that cache.
3. Bind the Desktop Shell components' visual foundation to the shared palette.
4. Validate palette derivation against real wallpaper files and lint all QML.

Validation:
- Exercise palette generation for representative light and dark wallpapers.
- Compile the backend, QML-lint every changed shell, and run `git diff --check`.

Risks:
- A wallpaper with no saturated colors receives a derived neutral accent to
  preserve contrast and legibility.
- Windows firewall, Sunshine's selected encoder, and its audio driver require
  validation on the Windows host.

## Dynamic Island dock prototype

Goal: replace the Island's always-open dashboard with a compact icon dock and
reveal the existing Wi-Fi, Bluetooth, audio, or controls content beneath it.

Scope:
- Preserve the current data sources and action handlers.
- Keep the dock visible while one section is open.
- Reuse the existing section views rather than introducing a new backend.

Steps:
1. Add a dock-only resting state and an explicit controls section.
2. Place the existing section content below the dock and preserve dismissal.
3. Validate QML syntax and whitespace; live visual review remains required.

Risks:
- The existing section layouts are taller than the dock, so their final visual
  balance must be assessed in the active Wayland session.

## Display profiles inside Dynamic Island

Goal: expose the existing laptop, external, extended, and mirrored display
profiles from the Island's Configuración section.

Scope:
- Reuse `screen-manager.sh status` and `apply`; do not duplicate Hyprland
  monitor commands in QML.
- Present the four profiles as an icon-only subpanel styled like logout.
- Keep the standalone Display Center and `Super + S` untouched for rollback.

Steps:
1. Read display status and select the first external output when present.
2. Add the display subsection and four profile actions to Configuración.
3. Validate QML and the existing display backend syntax; verify live hardware
   behavior in the active Wayland session.

Risks:
- The embedded first iteration does not expose a multi-external-output picker;
  the standalone Display Center remains available for that case.

## Xiaomi external display mode

Goal: keep the Xiaomi Mi Monitor at a supported 60 Hz mode when applying Display Center profiles.

Scope: preserve all existing profiles and other monitor preferences; change only the selected Xiaomi output's mode and scale.

Assumptions: the monitor advertises 1440p at 59.95 Hz or 1080p at 60 Hz.

Steps: select a supported mode from the reported modes, reuse it in the three external profiles, and document the behavior.

Validation: shell syntax, simulated monitor data and generated Lua for each profile, and installed backend consistency.

Risks: actual modesetting remains subject to Hyprland and dock stability; test without invoking the live compositor.

## Spotify authentication in Soloist Island

Goal: expose Spotify authorization directly in the music drawer.

Scope: reuse the existing OAuth helper, show progress and failures, and reload the current catalog view after authorization.

Assumptions: the Spotify client and redirect URI are configured and the desktop browser can open the consent screen.

Steps: add the header button, bound the interactive authorization wait, and update the catalog runbook.

Validation: QML lint, shell syntax, Python syntax, and installed configuration consistency.

Risks: completing real consent requires interaction with the Spotify account.

Follow-up: verify the independent Soloist Connect login, recover an unsuccessful session restoration by restarting the user service, and bound playback readiness retries. Validate the recovery path with a simulated failed login and with the live Soloist status command.
