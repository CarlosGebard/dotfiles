# Soloist local music

The Soloist Island uses MPD for local files and keeps Spotify playback in
Soloist. MPD listens only on `127.0.0.1:6600`; it never exposes the local
library to the network.

## First-time setup

Place supported music files below `~/Music`, then create MPD's state folders
and start its user service:

```sh
mkdir -p ~/.local/share/mpd/playlists ~/.local/state/mpd
systemctl --user enable --now mpd.service
mpc update
```

If the packaged user service is unavailable, start it manually for diagnosis:

```sh
mpd ~/.config/mpd/mpd.conf
```

Use `mpc status` to confirm MPD can connect. In the Soloist drawer, open the
**Playlists** destination (``) and choose **Local**. In that same place,
choosing **Spotify** shows your Spotify playlists. Local music is intentionally
available only through this selector; Spotify search, home, queue, and lyrics
stay in their respective destinations.

## Folder collections

The Local Library first shows the folders containing music. Select one to see
its tracks, or hover it and use the play icon to play the whole folder. The
same play icon appears in the folder header after opening it.

Playing a folder replaces MPD's temporary queue with every track under that
folder, then starts playback. It does not create or modify persistent playlist
files, and it does not affect Spotify's queue.

Selecting an individual local track replaces the temporary queue too, but
starts with that chosen track and shuffles the remaining tracks from its same
folder.

## Covers

For each track, the Island uses this local-only lookup order:

1. An image named `cover`, `folder`, or `front` beside the audio file (the
   filename is case-insensitive; JPG, JPEG, PNG, and WebP are supported).
2. The same image names in an `Artwork` subdirectory. If none use the expected
   names, it uses the first image in that directory.
3. Artwork embedded in the audio file. It is extracted once with `ffmpeg` to
   `~/.cache/soloist-local-covers` and reused from there.

Covers stay local and are never uploaded. The first load for a track that only
has embedded artwork can take a moment while its cache entry is created.

## Recovery

To refresh a stale library:

```sh
mpc update
```

If MPD cannot start, inspect:

```sh
systemctl --user status mpd.service
tail -n 80 ~/.local/state/mpd/mpd.log
```

To regenerate extracted embedded covers, remove only this cache and reopen the
local player:

```sh
rm -rf ~/.cache/soloist-local-covers
```

The Quickshell drawer reports the MPD connection error but Spotify/Soloist
continues to work independently.
