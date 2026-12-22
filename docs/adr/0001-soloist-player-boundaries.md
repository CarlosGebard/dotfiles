# ADR 0001: Keep playback and library access separate

## Status

Accepted.

## Context

Spotify Soloist provides local playback, queue access, and realtime events over
a loopback WebSocket. It does not expose the user's playlist library or search.
The Spotify Web API provides that metadata but needs a separate OAuth token;
Soloist's developer API key must not be reused for it.

## Decision

The QML player uses Soloist exclusively for playback and realtime state. A
separate in-process Web API client reads a short-lived `SPOTIFY_ACCESS_TOKEN`
from the environment to load the current user's playlists. The token is never
written to disk. Playlist selection sends its Spotify URI to Soloist's local
`play` command.

## Consequences

- Playback remains available without a Web API token.
- Playlist browsing reports a clear authorization-required state until a token
  is supplied.
- A future PKCE implementation can replace the environment token without
  changing the playback contract.
