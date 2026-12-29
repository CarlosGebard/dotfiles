// Minimal Dynamic Island proof of concept.
// Its top-edge silhouette and PanelWindow approach are adapted from
// https://github.com/rhythmcreative/hyprland (GPL-3.0-or-later).

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import QtWebSockets

ShellRoot {
    id: root

    property var panels: ({})
    property var soloistDrawers: ({})
    property string soloistWsUrl: ""
    property bool soloistConnected: false
    property bool soloistPlaying: false
    property string soloistTitle: "Conecta Spotify"
    property string soloistArtist: "Selecciona Soloist QML Demo en Spotify"
    property string soloistArtUrl: ""
    property string soloistCurrentUri: ""
    property string soloistAlbumName: ""
    property int soloistDurationMs: 0
    property int soloistPositionMs: 0
    property int soloistPositionBaseMs: 0
    property double soloistPositionTimestampMs: 0
    property int soloistVolume: 0
    property var soloistQueue: []
    property var spotifySearchResults: []
    property var spotifyPlaylists: []
    property var spotifyPlaylistTracks: []
    property var spotifyLikedTracks: []
    property var spotifyTopArtists: []
    property var spotifyTopTracks: []
    property var spotifyRecentTracks: []
    property string spotifyHomeRange: "short_term"
    property string selectedPlaylistName: ""
    property string selectedPlaylistUri: ""
    property string pendingTrackUri: ""
    property string spotifyMessage: ""
    property string spotifyQuery: ""
    property bool spotifyReconnectNeeded: false
    property bool spotifyReconnecting: false
    property bool soloistLoginFailed: false
    property bool soloistPlaybackReady: false
    property string pendingSpotifyPlayUri: ""
    property string pendingSpotifyPlayLabel: ""
    property int pendingSpotifyPlayAttempts: 0
    property var likedTrackUris: ({})
    property var likedCheckUris: []
    property int soloistTab: 4
    property string soloistToast: ""
    property bool soloistShuffle: false
    property bool shuffleInitialized: false
    property string spotifyUserId: ""
    property bool pendingLikedPlay: false
    property string lyricsStatus: "Selecciona una canción para ver sus letras"
    property string plainLyrics: ""
    property var lyricLines: []
    property string musicSource: "spotify"
    property string playbackSource: "spotify"
    property bool localConnected: false
    property bool localPlaying: false
    property string localTitle: "Biblioteca local"
    property string localArtist: "Inicia MPD para escuchar archivos locales"
    property string localArtUrl: ""
    property string localCurrentFile: ""
    property int localDurationMs: 0
    property int localPositionMs: 0
    property int localPositionBaseMs: 0
    property double localPositionTimestampMs: 0
    property var localItems: []
    property var localFolders: []
    property var localQueue: []
    property string localFolderPath: ""
    property string localFolderName: ""
    property bool localSearchActive: false
    property string localMessage: ""
    property var localCommandArgs: []
    property string localRequest: ""
    property var cavaSpectrum: []
    property string playerTitle: playbackSource === "local" ? localTitle : soloistTitle
    property string playerArtist: playbackSource === "local" ? localArtist : soloistArtist
    property string playerArtUrl: playbackSource === "local" ? localArtUrl : soloistArtUrl
    property bool playerPlaying: playbackSource === "local" ? localPlaying : soloistPlaying
    property int playerDurationMs: playbackSource === "local" ? localDurationMs : soloistDurationMs
    property int playerPositionMs: playbackSource === "local" ? localPositionMs : soloistPositionMs
    property bool theaterSeeking: false
    property int theaterSeekPositionMs: 0
    property real volume: 0
    property bool muted: false
    property bool volumeReady: false
    property real brightness: 0
    property bool wifiEnabled: false
    property string wifiName: "Checking…"
    property var wifiNetworks: []
    property string wifiConnectSsid: ""
    property string wifiConnectPassword: ""
    property string wifiMessage: ""
    property string wifiConnectingSsid: ""
    property bool bluetoothEnabled: false
    property bool bluetoothScanning: false
    property var bluetoothDevices: []
    property string bluetoothMessage: ""
    property string bluetoothAction: ""
    property string bluetoothAddress: ""
    property string bluetoothConnectingAddress: ""
    property var audioSinks: []
    property var audioSources: []
    property var audioApps: []
    property string audioSinkId: ""
    property string audioSourceId: ""
    property string audioControlId: ""
    property int audioControlVolume: 0
    property bool workActive: false
    property string activeHabitName: ""
    property string workTodayDuration: "00:00:00"
    property bool workActionPending: false
    property string workMessage: ""
    property string workActionOutput: ""
    property string workActionCommand: ""
    property bool workGoogleSyncWarning: false
    property var displayMonitors: []
    property string displayProfile: "custom"
    property string displayOutput: ""
    property string displayMessage: ""
    property string displayPendingProfile: ""
    property bool displayLoading: false
    property bool displayApplying: false
    property bool wallpaperAccentReady: false
    property color wallpaperAccent: "#1ed760"
    property color wallpaperAccentAlt: "#159947"
    property color wallpaperAccentForeground: "#07170c"
    readonly property color base: "#800a0a0a"
    readonly property color surface: "#d60e0e0e"
    readonly property color surfaceHover: "#e60e0e0e"
    readonly property color foreground: "#f1f1f1"
    readonly property color mutedForeground: "#94f1f1f1"
    readonly property color accent: wallpaperAccentReady ? wallpaperAccent : "#1ed760"
    readonly property color accentAlt: wallpaperAccentReady ? wallpaperAccentAlt : "#159947"
    readonly property color accentForeground: wallpaperAccentReady ? wallpaperAccentForeground : "#07170c"
    readonly property string habitProject: Quickshell.env("HOME") + "/Documents/01-Proyects/personal-os"
    readonly property string habitUv: Quickshell.env("HOME") + "/.local/share/mise/installs/uv/latest/uv-x86_64-unknown-linux-musl/uv"
    readonly property string displayBackend: Quickshell.env("HOME") + "/.local/bin/screen-manager.sh"

    component NeutralSlider: Slider {
        id: control
        implicitHeight: 18
        background: Rectangle {
            x: control.leftPadding
            y: control.topPadding + control.availableHeight / 2 - height / 2
            width: control.availableWidth
            height: 4
            radius: 2
            color: "#30f1f1f1"
            Rectangle {
                width: parent.width * control.visualPosition
                height: parent.height
                radius: parent.radius
                color: root.accent
            }
        }
        handle: Rectangle {
            x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
            y: control.topPadding + control.availableHeight / 2 - height / 2
            width: 12
            height: 12
            radius: 6
            color: root.foreground
            border.color: "#40000000"
            border.width: 1
        }
    }

    function soloistCommand(command, extra) {
        if (!soloistConnected)
            return false
        if (command === "play") {
            if (localPlaying)
                runLocal("pause")
            playbackSource = "spotify"
        }
        const payload = extra || {}
        payload.type = "command"
        payload.command = command
        soloistSocket.sendTextMessage(JSON.stringify(payload))
        return true
    }

    function requestSpotifyPlay(uri, label) {
        if (uri === "") {
            spotifyMessage = "Esta canción no tiene una URI reproducible."
            return
        }
        if (localPlaying)
            runLocal("pause")
        playbackSource = "spotify"
        pendingSpotifyPlayUri = uri
        pendingSpotifyPlayLabel = label || "selección"
        pendingSpotifyPlayAttempts = 0
        spotifyMessage = "Preparando Spotify…"
        showSoloistToast(spotifyMessage)
        tryPendingSpotifyPlay()
    }

    function tryPendingSpotifyPlay() {
        if (pendingSpotifyPlayUri === "")
            return
        if (pendingSpotifyPlayAttempts >= 12) {
            spotifyMessage = "Spotify tardó demasiado en estar listo. Inténtalo otra vez."
            showSoloistToast("Spotify no respondió a tiempo")
            pendingSpotifyPlayUri = ""
            pendingSpotifyPlayLabel = ""
            return
        }
        pendingSpotifyPlayAttempts += 1
        if (!soloistConnected) {
            spotifyMessage = "Conectando el reproductor de Spotify…"
            return
        }
        if (!soloistPlaybackReady) {
            soloistCommand("activate")
            soloistCommand("get_state")
            return
        }
        soloistCommand("play", { uri: pendingSpotifyPlayUri })
        spotifyMessage = "Reproduciendo " + pendingSpotifyPlayLabel + "…"
    }

    function playbackTime(milliseconds) {
        const seconds = Math.max(0, Math.floor(milliseconds / 1000))
        return Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0")
    }

    function applyCavaFrame(frame) {
        const values = frame.trim().split(";").map(value => Math.max(0, Math.min(100, Number(value)) / 100)).filter(value => !isNaN(value))
        if (values.length > 1)
            cavaSpectrum = values
    }

    function applyLocalState(value) {
        if (!value.ok) {
            localConnected = false
            localMessage = value.error || "No se pudo conectar con MPD"
            return
        }
        localConnected = true
        localMessage = ""
        localPlaying = value.playing || false
        if (localPlaying)
            playbackSource = "local"
        localPositionMs = value.positionMs || 0
        localPositionBaseMs = localPositionMs
        localPositionTimestampMs = Date.now()
        localDurationMs = value.durationMs || 0
        const track = value.track || {}
        localTitle = track.title || "Biblioteca local"
        localArtist = track.artist || "Artista desconocido"
        localArtUrl = track.art || ""
        localCurrentFile = track.file || ""
    }

    function runLocal(action, args) {
        if (localProcess.running)
            return
        if ((action === "play" || action === "play-file" || action === "play-file-shuffled" || action === "play-folder") && soloistPlaying)
            soloistCommand("pause")
        if (action === "play" || action === "play-file" || action === "play-file-shuffled" || action === "play-folder")
            playbackSource = "local"
        localRequest = action
        localCommandArgs = [action].concat(args || [])
        localProcess.running = true
    }

    function openLocalLibrary() {
        musicSource = "local"
        localFolderPath = ""
        localFolderName = ""
        localSearchActive = false
        runLocal("folders")
    }

    function openLocalFolder(folder) {
        localFolderPath = folder.path || ""
        localFolderName = folder.name || localFolderPath
        localSearchActive = false
        runLocal("folder", [localFolderPath])
    }

    function playerControl(action, value) {
        if (playbackSource === "local") {
            const command = action === "toggle" ? (localPlaying ? "pause" : "play") : action
            runLocal(command, value === undefined ? [] : [String(value)])
            return
        }
        if (action === "toggle") soloistCommand(soloistPlaying ? "pause" : "play")
        else if (action === "prev") soloistCommand("skip_prev")
        else if (action === "next") soloistCommand("skip_next")
        else if (action === "seek") soloistCommand("seek", { position_ms: value })
    }

    function applyOptimisticSeek(positionMs) {
        if (playbackSource === "local") {
            localPositionBaseMs = positionMs
            localPositionTimestampMs = Date.now()
            localPositionMs = positionMs
        } else {
            soloistPositionBaseMs = positionMs
            soloistPositionTimestampMs = Date.now()
            soloistPositionMs = positionMs
        }
    }

    function parseSoloistEntity(entity) {
        const decorations = entity.decorations || {}
        const visual = decorations.visual_identity || {}
        const covers = visual.cover || []
        return {
            title: ((decorations.identity || {}).name || "Untitled"),
            artist: (entity.creators || []).map(creator => ((creator.decorations || {}).identity || {}).name).filter(Boolean).join(", "),
            art: covers.length ? covers[covers.length - 1].url : "",
            album: (((decorations.parent || {}).entity || {}).decorations || {}).identity ? ((((decorations.parent || {}).entity || {}).decorations || {}).identity.name || "") : ""
        }
    }

    function applySoloistItem(entity) {
        const previousUri = soloistCurrentUri
        soloistCurrentUri = entity.uri || ""
        const item = parseSoloistEntity(entity)
        soloistTitle = item.title
        soloistArtist = item.artist || "Spotify"
        soloistArtUrl = item.art
        soloistAlbumName = item.album
        const playback = ((entity.decorations || {}).playback) || entity.playback || {}
        soloistDurationMs = playback.duration_ms || entity.duration_ms || 0
        refreshLikedStates([entity])
        if (soloistCurrentUri !== previousUri)
            refreshLyrics()
    }

    function applySoloistState(state) {
        soloistPlaying = state.status === "playing"
        if (soloistPlaying)
            playbackSource = "spotify"
        soloistVolume = state.volume || 0
        if (state.options && !shuffleInitialized) {
            soloistShuffle = state.options.shuffle === true
            shuffleInitialized = true
        }
        if (state.item)
            applySoloistItem(state.item)
        if (state.position)
            syncSoloistPosition(state.position)
    }

    function syncSoloistPosition(position) {
        soloistPositionBaseMs = position.position_ms || 0
        soloistPositionTimestampMs = Date.now()
        soloistPositionMs = soloistPositionBaseMs
    }

    function refreshLyrics() {
        lyricLines = []
        plainLyrics = ""
        if (soloistTitle === "" || soloistArtist === "" || soloistTitle === "Conecta Spotify") {
            lyricsStatus = "Selecciona una canción para ver sus letras"
            return
        }
        lyricsStatus = "Buscando letras…"
        if (!lyricsFetchProcess.running)
            lyricsFetchProcess.running = true
    }

    function applyLyrics(result) {
        const synced = result.syncedLyrics || ""
        plainLyrics = result.plainLyrics || ""
        const lines = []
        synced.split("\n").forEach(rawLine => {
            const match = rawLine.match(/^\[(\d+):(\d+(?:\.\d+)?)\]\s*(.*)$/)
            if (match)
                lines.push({ time: Number(match[1]) * 60 + Number(match[2]), text: match[3] })
        })
        lyricLines = lines
        if (lines.length > 0)
            lyricsStatus = "Letras sincronizadas · LRCLIB"
        else if (plainLyrics !== "")
            lyricsStatus = "Letras · LRCLIB"
        else
            lyricsStatus = result.instrumental ? "Pista instrumental" : "No hay letras disponibles para esta canción"
    }

    function habitCommand(args) {
        return "UV_CACHE_DIR=/tmp/victus-uv-cache \"" + habitUv + "\" run --directory \""
            + habitProject + "\" --no-sync habit " + args + " 2>&1"
    }

    function refreshWorkState() {
        if (!habitStatusProcess.running)
            habitStatusProcess.running = true
    }

    function toggleWork() {
        if (workActionPending)
            return
        if (activeHabitName !== "" && !workActive) {
            workMessage = "Another habit is active: " + activeHabitName
            return
        }
        const shouldStart = !workActive
        workActionCommand = shouldStart ? "start work" : "stop"
        workActive = shouldStart
        activeHabitName = shouldStart ? "work" : ""
        workActionPending = true
        workMessage = ""
        workGoogleSyncWarning = false
        workActionOutput = ""
        habitActionProcess.running = true
    }

    Component.onCompleted: {
        refreshWorkState()
        refreshSpotifyHome()
        refreshWallpaperAccent()
        soloistEndpointProcess.running = true
        spotifyStatusProcess.running = true
        spotifyProfileProcess.running = true
    }

    function refreshWallpaperAccent() {
        if (!wallpaperThemeProcess.running)
            wallpaperThemeProcess.running = true
    }

    function refreshDisplayProfiles() {
        if (!displayStatusProcess.running && !displayApplying) {
            displayLoading = true
            displayStatusProcess.running = true
        }
    }

    function applyDisplayProfile(profile) {
        if (displayApplying)
            return
        if (profile !== "laptop" && !displayOutput) {
            displayMessage = "Conecta una pantalla externa para usar este perfil."
            return
        }
        displayApplying = true
        displayPendingProfile = profile
        displayMessage = "Aplicando perfil…"
        displayApplyProcess.command = [displayBackend, "apply", profile, displayOutput]
        displayApplyProcess.running = true
    }

    Process {
        id: wallpaperThemeProcess
        command: [Quickshell.env("HOME") + "/.local/bin/desktop-wallpaper-backend", "theme"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const theme = JSON.parse(text).theme
                    if (!theme || !/^#[0-9a-fA-F]{6}$/.test(theme.accent) || !/^#[0-9a-fA-F]{6}$/.test(theme.accentMuted))
                        return
                    root.wallpaperAccent = theme.accent
                    root.wallpaperAccentAlt = theme.accentMuted
                    root.wallpaperAccentForeground = /^#[0-9a-fA-F]{6}$/.test(theme.accentForeground) ? theme.accentForeground : "#07170c"
                    root.wallpaperAccentReady = true
                } catch (error) {
                    root.wallpaperAccentReady = false
                }
            }
        }
    }

    Process {
        id: displayStatusProcess
        command: [root.displayBackend, "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.displayLoading = false
                try {
                    const result = JSON.parse(text.trim())
                    if (result.status !== "ok")
                        throw new Error()
                    root.displayMonitors = result.monitors || []
                    root.displayProfile = result.activeProfile || "custom"
                    const external = root.displayMonitors.filter(monitor => monitor.kind === "external")
                    root.displayOutput = external.length ? external[0].name : ""
                    root.displayMessage = external.length
                        ? "Pantalla externa: " + root.displayOutput
                        : "Sin pantalla externa conectada."
                } catch (error) {
                    root.displayMonitors = []
                    root.displayOutput = ""
                    root.displayMessage = "No se pudo consultar Hyprland."
                }
            }
        }
    }

    Process {
        id: displayApplyProcess
        stdout: StdioCollector {
            onStreamFinished: {
                root.displayApplying = false
                try {
                    const result = JSON.parse(text.trim())
                    root.displayMessage = result.status === "ok" ? "Perfil aplicado." : (result.message || "No se pudo aplicar el perfil.")
                } catch (error) {
                    root.displayMessage = "No se pudo aplicar el perfil."
                }
                root.refreshDisplayProfiles()
            }
        }
    }

    Process {
        id: soloistEndpointProcess
        command: ["bash", "-c", "d=\"$HOME/dotfiles/experiments/soloist-qml/.soloist/live-data\"; test -r \"$d/ws.addr\" && test -r \"$d/ws.port\" && printf 'ws://%s:%s' \"$(cat \"$d/ws.addr\")\" \"$(cat \"$d/ws.port\")\""]
        stdout: StdioCollector { onStreamFinished: root.soloistWsUrl = text.trim() }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: {
            if (!root.soloistConnected && !soloistEndpointProcess.running)
                soloistEndpointProcess.running = true
        }
    }

    Timer {
        interval: 500
        running: root.pendingSpotifyPlayUri !== ""
        repeat: true
        onTriggered: root.tryPendingSpotifyPlay()
    }

    Timer {
        interval: 250
        running: true
        repeat: true
        onTriggered: {
            if (root.soloistPlaying && root.soloistPositionTimestampMs > 0)
                root.soloistPositionMs = Math.min(root.soloistDurationMs || Number.MAX_SAFE_INTEGER, root.soloistPositionBaseMs + Date.now() - root.soloistPositionTimestampMs)
        }
    }

    Timer {
        interval: 250
        running: root.localPlaying && root.localPositionTimestampMs > 0
        repeat: true
        onTriggered: root.localPositionMs = Math.min(root.localDurationMs || Number.MAX_SAFE_INTEGER, root.localPositionBaseMs + Date.now() - root.localPositionTimestampMs)
    }

    Timer {
        interval: 2000
        running: !localProcess.running
        repeat: true
        onTriggered: root.runLocal("state")
    }

    Process {
        id: localProcess
        command: [Quickshell.env("HOME") + "/.local/bin/media-local"].concat(root.localCommandArgs)
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const value = JSON.parse(text)
                    if (root.localRequest === "search" || root.localRequest === "library" || root.localRequest === "folder")
                        root.localItems = value.items || []
                    else if (root.localRequest === "folders")
                        root.localFolders = value.items || []
                    else if (root.localRequest === "queue")
                        root.localQueue = value.items || []
                    else
                        root.applyLocalState(value)
                    if (!value.ok)
                        root.applyLocalState(value)
                } catch (error) {
                    root.localConnected = false
                    root.localMessage = "Respuesta inválida de MPD"
                }
            }
        }
        onExited: code => {
            if (code !== 0 && root.localMessage === "")
                root.localMessage = "MPD no está disponible"
        }
    }

    Timer {
        interval: 3000
        running: root.soloistTab === 2 && root.soloistQueue.length === 0
        repeat: true
        onTriggered: root.soloistCommand("get_queue", { limit: 20 })
    }

    Process {
        id: lyricsFetchProcess
        command: ["bash", "-c", "curl -sS -G --connect-timeout 4 --max-time 8 --data-urlencode \"track_name=$1\" --data-urlencode \"artist_name=$2\" --data-urlencode \"album_name=$3\" --data-urlencode \"duration=$4\" https://lrclib.net/api/get", "lyrics", root.soloistTitle, root.soloistArtist, root.soloistAlbumName, Math.max(1, Math.round(root.soloistDurationMs / 1000)).toString()]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(text)
                    root.applyLyrics(result)
                } catch (error) {
                    root.lyricsStatus = "No se pudieron cargar las letras"
                }
            }
        }
        onExited: code => {
            if (code !== 0 && root.lyricsStatus === "Buscando letras…")
                root.lyricsStatus = "No se pudieron cargar las letras"
        }
    }

    WebSocket {
        id: soloistSocket
        url: root.soloistWsUrl
        active: root.soloistWsUrl !== ""
        onStatusChanged: {
            root.soloistConnected = status === WebSocket.Open
            if (status === WebSocket.Open) {
                root.soloistPlaybackReady = false
                root.soloistCommand("activate")
                root.soloistCommand("get_state")
                root.soloistCommand("get_queue", { limit: 20 })
            } else {
                root.soloistPlaybackReady = false
            }
        }
        onTextMessageReceived: message => {
            try {
                const event = JSON.parse(message)
                if (event.type === "playback_state") {
                    root.soloistPlaybackReady = true
                    root.soloistLoginFailed = false
                    root.applySoloistState(event)
                    if (root.pendingSpotifyPlayUri !== "" && ((event.item || {}).uri === root.pendingSpotifyPlayUri || event.status === "playing" || event.status === "buffering")) {
                        root.spotifyMessage = ""
                        root.showSoloistToast("Reproduciendo " + root.pendingSpotifyPlayLabel)
                        root.pendingSpotifyPlayUri = ""
                        root.pendingSpotifyPlayLabel = ""
                        root.applyShuffleToPlayer()
                    }
                }
                else if (event.type === "track_changed") {
                    root.applySoloistItem(event.item)
                    if ((event.item || {}).uri === root.pendingSpotifyPlayUri) {
                        root.spotifyMessage = ""
                        root.showSoloistToast("Reproduciendo " + root.pendingSpotifyPlayLabel)
                        root.pendingSpotifyPlayUri = ""
                        root.pendingSpotifyPlayLabel = ""
                    }
                }
                else if (event.type === "playback_changed") {
                    root.soloistPlaying = event.status === "playing"
                    if (root.soloistPlaying)
                        root.playbackSource = "spotify"
                    root.soloistPositionBaseMs = root.soloistPositionMs
                    root.soloistPositionTimestampMs = Date.now()
                }
                else if (event.type === "volume_changed") root.soloistVolume = event.volume
                else if (event.type === "position_sync") root.syncSoloistPosition(event.position || {})
                else if (event.type === "queue_changed") {
                    root.soloistQueue = event.upcoming || event.queue || event.items || []
                    root.refreshLikedStates(root.soloistQueue)
                }
                else if (event.type === "error") {
                    root.spotifyMessage = event.message || "Soloist no pudo reproducir esta canción."
                    if (/not logged in|authentication required|requires authentication|login required/i.test(root.spotifyMessage)) {
                        root.soloistLoginFailed = true
                        root.spotifyMessage = "El reproductor necesita autenticación. Pulsa Reconectar Spotify."
                    }
                    root.showSoloistToast(root.spotifyMessage)
                    root.pendingSpotifyPlayUri = ""
                    root.pendingSpotifyPlayLabel = ""
                }
            } catch (error) {
                root.spotifyMessage = "Respuesta inválida del reproductor de Spotify."
            }
        }
    }

    function searchSpotify(query) {
        spotifyQuery = query
        if (query.trim() === "") return
        spotifySearchProcess.running = true
    }

    function reconnectSpotify() {
        if (spotifyReconnectProcess.running)
            return
        spotifyReconnecting = true
        spotifyMessage = "Abriendo Spotify para reconectar…"
        showSoloistToast(spotifyMessage)
        spotifyReconnectProcess.running = true
    }

    function refreshSpotifyHome() {
        if (!spotifyTopArtistsProcess.running)
            spotifyTopArtistsProcess.running = true
        if (!spotifyTopTracksProcess.running)
            spotifyTopTracksProcess.running = true
        if (!spotifyRecentTracksProcess.running)
            spotifyRecentTracksProcess.running = true
    }

    function openLikedSongs() {
        musicSource = "spotify"
        soloistTab = 5
        if (!spotifyLikedTracksProcess.running)
            spotifyLikedTracksProcess.running = true
    }

    function toggleShuffle() {
        soloistShuffle = !soloistShuffle
        shuffleInitialized = true
        if (soloistConnected)
            soloistCommand("set_shuffle", { enabled: soloistShuffle })
        showSoloistToast(soloistShuffle ? "Aleatorio activado" : "Reproducción en orden")
    }

    function applyShuffleToPlayer() {
        if (soloistConnected && playbackSource === "spotify")
            soloistCommand("set_shuffle", { enabled: soloistShuffle })
    }

    function capturePlayer() {
        if (captureProcess.running)
            return
        captureProcess.running = true
    }

    function playPlaylist(uri, name) {
        if (uri === "")
            return
        requestSpotifyPlay(uri, name || "playlist")
        showSoloistToast((soloistShuffle ? "Aleatorio · " : "En orden · ") + (name || "playlist"))
    }

    function playLikedSongs() {
        if (musicSource !== "spotify")
            return
        soloistTab = 5
        if (spotifyUserId === "") {
            pendingLikedPlay = true
            spotifyProfileProcess.running = true
            showSoloistToast("Preparando tus canciones favoritas…")
            return
        }
        requestSpotifyPlay("spotify:user:" + spotifyUserId + ":collection", "Canciones favoritas")
        showSoloistToast((soloistShuffle ? "Aleatorio · " : "En orden · ") + "Canciones favoritas")
    }

    function trackUri(entry) {
        return entry.uri || ((entry.item || {}).uri || "")
    }

    function isLiked(uri) {
        return uri !== "" && likedTrackUris[uri] === true
    }

    function refreshLikedStates(entries) {
        const uris = []
        entries.forEach(entry => {
            const uri = trackUri(entry)
            if (uri !== "" && uris.indexOf(uri) === -1)
                uris.push(uri)
        })
        if (uris.length === 0 || spotifyLikedStatusProcess.running)
            return
        likedCheckUris = uris
        spotifyLikedStatusProcess.running = true
    }

    function showSoloistToast(message) { soloistToast = message; soloistToastTimer.restart() }
    Timer { id: soloistToastTimer; interval: 2400; repeat: false; onTriggered: root.soloistToast = "" }

    function openPlaylist(playlist) {
        selectedPlaylistName = playlist.name || "Playlist"
        selectedPlaylistUri = playlist.uri || ""
        spotifyPlaylistTracksProcess.running = true
    }

    function toggleLiked(uri) {
        if (uri === "" || spotifyLikeProcess.running)
            return
        spotifyLikeUri = uri
        spotifyLikeDesired = !isLiked(uri)
        spotifyLikeProcess.running = true
    }
    property string spotifyLikeUri: ""
    property bool spotifyLikeDesired: false

    Process {
        id: spotifyStatusProcess
        command: ["bash", "-c", "t=\"$XDG_RUNTIME_DIR/spotify-island-token.json\"; test -r \"$t\" || exit 42; token=$(jq -r .access_token \"$t\"); test -n \"$token\" && test \"$token\" != null || exit 42; curl -fsS --connect-timeout 4 --max-time 8 -G -H \"Authorization: Bearer $token\" --data-urlencode 'q=spotify' --data-urlencode 'type=track' --data-urlencode 'limit=1' https://api.spotify.com/v1/search >/dev/null", "spotify-status"]
        onExited: code => {
            root.spotifyReconnectNeeded = code !== 0
            if (code !== 0 && !root.spotifyReconnecting)
                root.spotifyMessage = "Spotify requiere reconexión."
        }
    }

    Timer {
        interval: 300000
        running: true
        repeat: true
        onTriggered: {
            if (!spotifyStatusProcess.running && !spotifyReconnectProcess.running)
                spotifyStatusProcess.running = true
        }
    }

    Process {
        id: spotifyReconnectProcess
        command: [Quickshell.env("HOME") + "/.local/bin/spotify-reconnect"]
        onExited: code => {
            root.spotifyReconnecting = false
            if (code === 0 || code === 3) {
                root.spotifyReconnectNeeded = false
                root.soloistLoginFailed = code === 3
                root.spotifyMessage = code === 3 ? "Catálogo conectado. El reproductor no pudo iniciar sesión." : "Spotify conectado."
                root.showSoloistToast(root.spotifyMessage)
                root.refreshSpotifyHome()
                if (!spotifyPlaylistProcess.running)
                    spotifyPlaylistProcess.running = true
                if (root.soloistTab === 0 && root.spotifyQuery.trim() !== "")
                    root.searchSpotify(root.spotifyQuery)
                if (root.soloistTab === 1 && root.selectedPlaylistUri !== "" && !spotifyPlaylistTracksProcess.running)
                    spotifyPlaylistTracksProcess.running = true
                if (root.soloistTab === 5 && !spotifyLikedTracksProcess.running)
                    spotifyLikedTracksProcess.running = true
                spotifyStatusProcess.running = true
                soloistEndpointProcess.running = true
            } else {
                root.spotifyReconnectNeeded = true
                root.spotifyMessage = "No se completó la reconexión de Spotify."
                root.showSoloistToast(root.spotifyMessage)
            }
        }
    }

    Process {
        id: spotifyLikeProcess
        command: ["bash", "-c", "t=\"$XDG_RUNTIME_DIR/spotify-island-token.json\"; test -r \"$t\" || exit 42; curl -fsS -G -X \"$2\" -H \"Authorization: Bearer $(jq -r .access_token \"$t\")\" --data-urlencode \"uris=$1\" https://api.spotify.com/v1/me/library", "library", root.spotifyLikeUri, root.spotifyLikeDesired ? "PUT" : "DELETE"]
        onExited: code => {
            if (code === 0) {
                const next = Object.assign({}, root.likedTrackUris)
                next[root.spotifyLikeUri] = root.spotifyLikeDesired
                root.likedTrackUris = next
            }
            root.showSoloistToast(code === 0 ? (root.spotifyLikeDesired ? "Guardada en canciones favoritas" : "Eliminada de canciones favoritas") : "No se pudo actualizar favoritas")
        }
    }

    Process {
        id: spotifyLikedStatusProcess
        command: ["bash", "-c", "t=\"$XDG_RUNTIME_DIR/spotify-island-token.json\"; test -r \"$t\" || exit 42; curl -fsS -G -H \"Authorization: Bearer $(jq -r .access_token \"$t\")\" --data-urlencode \"uris=$1\" https://api.spotify.com/v1/me/library/contains", "liked", root.likedCheckUris.join(",")]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const states = JSON.parse(text)
                    const next = Object.assign({}, root.likedTrackUris)
                    root.likedCheckUris.forEach((uri, index) => next[uri] = states[index] === true)
                    root.likedTrackUris = next
                } catch (error) {}
            }
        }
    }

    Process {
        id: spotifySearchProcess
        command: ["bash", "-c", "t=\"$XDG_RUNTIME_DIR/spotify-island-token.json\"; test -r \"$t\" || exit 42; curl -fsS -G -H \"Authorization: Bearer $(jq -r .access_token \"$t\")\" --data-urlencode \"q=$1\" --data-urlencode \"type=track\" --data-urlencode \"limit=10\" https://api.spotify.com/v1/search", "bash", root.spotifyQuery]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.spotifySearchResults = JSON.parse(text).tracks.items || []; root.refreshLikedStates(root.spotifySearchResults); root.spotifyMessage = ""; root.spotifyReconnectNeeded = false }
                catch (error) { root.spotifyMessage = "Spotify devolvió una respuesta inválida." }
            }
        }
        onExited: code => { if (code !== 0) { root.spotifyReconnectNeeded = true; root.spotifyMessage = code === 42 ? "Spotify requiere reconexión." : "No se pudo buscar en Spotify." } }
    }

    Process {
        id: spotifyPlaylistTracksProcess
        command: ["bash", "-c", "t=\"$XDG_RUNTIME_DIR/spotify-island-token.json\"; test -r \"$t\" || exit 42; id=\"${1##*:}\"; curl -fsS -H \"Authorization: Bearer $(jq -r .access_token \"$t\")\" \"https://api.spotify.com/v1/playlists/$id/items?limit=50\"", "bash", root.selectedPlaylistUri]
        stdout: StdioCollector { onStreamFinished: { try { root.spotifyPlaylistTracks = JSON.parse(text).items || []; root.refreshLikedStates(root.spotifyPlaylistTracks); root.spotifyMessage = "" } catch (error) { root.spotifyMessage = "No se pudieron cargar las canciones." } } }
        onExited: code => { if (code !== 0) root.spotifyMessage = "No se pudo abrir esta playlist." }
    }

    Process {
        id: spotifyLikedTracksProcess
        command: ["bash", "-c", "t=\"$XDG_RUNTIME_DIR/spotify-island-token.json\"; test -r \"$t\" || exit 42; curl -fsS -G -H \"Authorization: Bearer $(jq -r .access_token \"$t\")\" --data-urlencode \"limit=50\" https://api.spotify.com/v1/me/tracks", "liked"]
        stdout: StdioCollector { onStreamFinished: { try { root.spotifyLikedTracks = (JSON.parse(text).items || []).map(entry => entry.track).filter(Boolean); root.refreshLikedStates(root.spotifyLikedTracks); root.spotifyMessage = "" } catch (error) { root.spotifyMessage = "No se pudieron cargar tus canciones favoritas." } } }
        onExited: code => { if (code !== 0) root.spotifyMessage = "No se pudieron cargar tus canciones favoritas." }
    }

    Process {
        id: spotifyProfileProcess
        command: ["bash", "-c", "t=\"$XDG_RUNTIME_DIR/spotify-island-token.json\"; test -r \"$t\" || exit 42; curl -fsS --connect-timeout 4 --max-time 8 -H \"Authorization: Bearer $(jq -r .access_token \"$t\")\" https://api.spotify.com/v1/me", "me"]
        stdout: StdioCollector { onStreamFinished: { try { root.spotifyUserId = JSON.parse(text).id || "" } catch (error) { root.spotifyUserId = "" } if (root.pendingLikedPlay && root.spotifyUserId !== "") { root.pendingLikedPlay = false; root.playLikedSongs() } } }
        onExited: code => { if (code !== 0 && root.pendingLikedPlay) { root.pendingLikedPlay = false; root.showSoloistToast("No se pudo preparar tus canciones favoritas") } }
    }

    Process {
        id: captureProcess
        command: ["bash", "-c", "d=\"${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots\"; mkdir -p \"$d\" && grim -t png \"$d/soloist_$(date +%Y%m%d_%H%M%S).png\""]
        onExited: code => root.showSoloistToast(code === 0 ? "Captura guardada en Pictures/Screenshots" : "No se pudo guardar la captura")
    }

    Process {
        id: spotifyTopArtistsProcess
        command: ["bash", "-c", "t=\"$XDG_RUNTIME_DIR/spotify-island-token.json\"; test -r \"$t\" || exit 42; curl -fsS -G -H \"Authorization: Bearer $(jq -r .access_token \"$t\")\" --data-urlencode \"time_range=$1\" --data-urlencode \"limit=8\" https://api.spotify.com/v1/me/top/artists", "top-artists", root.spotifyHomeRange]
        stdout: StdioCollector { onStreamFinished: { try { root.spotifyTopArtists = JSON.parse(text).items || [] } catch (error) { root.spotifyMessage = "Autoriza Spotify para ver tus artistas top." } } }
    }

    Process {
        id: spotifyTopTracksProcess
        command: ["bash", "-c", "t=\"$XDG_RUNTIME_DIR/spotify-island-token.json\"; test -r \"$t\" || exit 42; curl -fsS -G -H \"Authorization: Bearer $(jq -r .access_token \"$t\")\" --data-urlencode \"time_range=$1\" --data-urlencode \"limit=10\" https://api.spotify.com/v1/me/top/tracks", "top-tracks", root.spotifyHomeRange]
        stdout: StdioCollector { onStreamFinished: { try { root.spotifyTopTracks = JSON.parse(text).items || []; root.refreshLikedStates(root.spotifyTopTracks) } catch (error) { root.spotifyMessage = "Autoriza Spotify para ver tus canciones top." } } }
    }

    Process {
        id: spotifyRecentTracksProcess
        command: ["bash", "-c", "t=\"$XDG_RUNTIME_DIR/spotify-island-token.json\"; test -r \"$t\" || exit 42; curl -fsS -G -H \"Authorization: Bearer $(jq -r .access_token \"$t\")\" --data-urlencode \"limit=10\" https://api.spotify.com/v1/me/player/recently-played", "recent"]
        stdout: StdioCollector { onStreamFinished: { try { root.spotifyRecentTracks = (JSON.parse(text).items || []).map(entry => entry.track).filter(Boolean); root.refreshLikedStates(root.spotifyRecentTracks) } catch (error) {} } }
    }

    Process {
        id: spotifyPlaylistProcess
        command: ["bash", "-c", "t=\"$XDG_RUNTIME_DIR/spotify-island-token.json\"; test -r \"$t\" || exit 42; curl -fsS -H \"Authorization: Bearer $(jq -r .access_token \"$t\")\" 'https://api.spotify.com/v1/me/playlists?limit=50'", "bash"]
        stdout: StdioCollector { onStreamFinished: { try { root.spotifyPlaylists = JSON.parse(text).items || []; root.spotifyMessage = "" } catch (error) { root.spotifyMessage = "No se pudieron leer tus playlists." } } }
        onExited: code => { if (code === 42) root.spotifyMessage = "Autoriza Spotify para cargar tus playlists." }
    }

    function activeAudioDeviceName(devices) {
        for (const device of devices) {
            if (device.active)
                return device.name
        }
        return "No device selected"
    }

    function audioDeviceKind(name) {
        const lowered = name.toLowerCase()
        if (lowered.includes("bluetooth")) return "Bluetooth"
        if (lowered.includes("hdmi") || lowered.includes("displayport")) return "Display audio"
        if (lowered.includes("usb") || lowered.includes("webcam") || lowered.includes("unitek")) return "USB audio"
        return "System audio"
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.refreshWorkState()
    }

    Process {
        id: habitStatusProcess
        command: ["bash", "-c", root.habitCommand("status; " + root.habitCommand("today work"))]
        stdout: StdioCollector {
            onStreamFinished: {
                const output = text.trim()
                const activeMatch = output.match(/^Active:\s+(.+?)\s+since\s+/m)
                const durationMatch = output.match(/^work\s+(\d{2}:\d{2}:\d{2})$/m)

                if (!root.workActionPending) {
                    root.workActive = activeMatch !== null && activeMatch[1] === "work"
                    root.activeHabitName = activeMatch ? activeMatch[1] : ""
                }
                if (durationMatch)
                    root.workTodayDuration = durationMatch[1]
                if (!activeMatch && !output.includes("No active habit"))
                    root.workMessage = "Tracker unavailable. Check the Island log."
                else if (!durationMatch)
                    root.workMessage = "Could not read today's work total."
                else if (!root.workGoogleSyncWarning)
                    root.workMessage = ""
            }
        }
    }

    Process {
        id: habitActionProcess
        command: ["bash", "-c", root.habitCommand(root.workActionCommand)]
        stdout: StdioCollector {
            onStreamFinished: root.workActionOutput = text
        }
        onExited: {
            root.workActionPending = false
            if (root.workActionOutput.includes("Warning: Google Sheets sync failed:")) {
                root.workGoogleSyncWarning = true
                root.workMessage = "Saved locally; Google Sheets sync is pending."
            } else if (root.workActionOutput.includes("Error:")) {
                root.workMessage = "Action reported an error; state refreshed. Check the Island log."
            }
            root.refreshWorkState()
        }
    }

    function run(command) {
        const environment = "export XDG_RUNTIME_DIR=\"${XDG_RUNTIME_DIR:-/run/user/$(id -u)}\"; "
            + "if [ -z \"${DBUS_SESSION_BUS_ADDRESS:-}\" ] && [ -S \"$XDG_RUNTIME_DIR/bus\" ]; then export DBUS_SESSION_BUS_ADDRESS=\"unix:path=$XDG_RUNTIME_DIR/bus\"; fi; "
        Quickshell.execDetached(["bash", "-c", environment + command + " >>\"$XDG_RUNTIME_DIR/dotfiles-island-actions.log\" 2>&1"])
    }

    function toggleWifi() {
        wifiToggleProcess.running = true
    }

    function toggleBluetooth() {
        bluetoothScanning = false
        bluetoothPowerProcess.running = true
    }

    function startBluetoothScan() {
        if (!bluetoothEnabled || bluetoothScanning)
            return
        bluetoothScanning = true
        bluetoothScanTimeoutTimer.restart()
        if (!bluetoothScanProcess.running)
            bluetoothScanProcess.running = true
    }

    function stopBluetoothScan() {
        bluetoothScanning = false
        bluetoothScanTimeoutTimer.stop()
        if (!bluetoothStopScanProcess.running)
            bluetoothStopScanProcess.running = true
        if (!bluetoothProcess.running)
            bluetoothProcess.running = true
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            volumeProcess.running = true
            brightnessProcess.running = true
            audioSinksProcess.running = true
            audioSourcesProcess.running = true
            audioAppsProcess.running = true
        }
    }

    Timer {
        interval: 15000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            wifiSummaryProcess.running = true
            bluetoothSummaryProcess.running = true
        }
    }

    Process {
        id: volumeProcess
        command: ["bash", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: {
                const raw = text.trim()
                root.muted = raw.includes("[MUTED]")
                const match = raw.match(/Volume:\s+([0-9.]+)/)
                if (match) {
                    root.volume = Math.min(1, parseFloat(match[1]))
                    root.volumeReady = true
                }
            }
        }
    }

    Timer {
        id: volumeApplyTimer
        interval: 60
        repeat: false
        onTriggered: root.run("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + Math.round(root.volume * 100) + "%")
    }

    Process {
        id: brightnessProcess
        command: ["bash", "-c", "brightnessctl -m 2>/dev/null | head -n1 | awk -F, '{print $4}' | tr -d '%'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const value = parseFloat(text.trim())
                if (!isNaN(value))
                    root.brightness = Math.max(0, Math.min(1, value / 100))
            }
        }
    }

    Process {
        id: wifiProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-wifi-helper", "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const status = JSON.parse(text.trim())
                    root.wifiEnabled = status.enabled === true
                    root.wifiNetworks = status.networks || []
                    const connected = root.wifiNetworks.find(network => network.connected)
                    root.wifiName = !root.wifiEnabled ? "Off" : (connected ? connected.ssid : "Disconnected")
                } catch (error) {
                    root.wifiEnabled = false
                    root.wifiName = "Unavailable"
                    root.wifiNetworks = []
                }
            }
        }
    }

    Process {
        id: wifiSummaryProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-wifi-helper", "summary"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const status = JSON.parse(text.trim())
                    root.wifiEnabled = status.enabled === true
                    root.wifiName = !root.wifiEnabled ? "Off" : (status.name || "Disconnected")
                } catch (error) {
                    root.wifiEnabled = false
                    root.wifiName = "Unavailable"
                }
            }
        }
    }

    Process {
        id: wifiToggleProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-wifi-helper", "toggle"]
        onExited: wifiProcess.running = true
    }

    Process {
        id: wifiRescanProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-wifi-helper", "rescan"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.wifiNetworks = JSON.parse(text.trim()) } catch (error) { root.wifiNetworks = [] }
            }
        }
        onExited: wifiProcess.running = true
    }

    Process {
        id: wifiConnectProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-wifi-helper", "connect", root.wifiConnectSsid, root.wifiConnectPassword]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(text.trim())
                    root.wifiMessage = result.status === "ok" ? "Connected" : (result.message || "Connection failed")
                } catch (error) {
                    root.wifiMessage = "Connection failed"
                }
            }
        }
        onExited: {
            root.wifiConnectingSsid = ""
            root.wifiConnectPassword = ""
            wifiProcess.running = true
        }
    }

    Process {
        id: bluetoothProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-bt-helper", "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const status = JSON.parse(text.trim())
                    root.bluetoothEnabled = status.powered === true
                    root.bluetoothDevices = status.devices || []
                } catch (error) {
                    root.bluetoothEnabled = false
                    root.bluetoothDevices = []
                }
            }
        }
    }

    Process {
        id: bluetoothSummaryProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-bt-helper", "summary"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.bluetoothEnabled = JSON.parse(text.trim()).powered === true
                } catch (error) {
                    root.bluetoothEnabled = false
                }
            }
        }
    }

    Process {
        id: bluetoothPowerProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-bt-helper", "power", root.bluetoothEnabled ? "off" : "on"]
        onExited: bluetoothProcess.running = true
    }

    Process {
        id: bluetoothScanProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-bt-helper", "scan"]
    }

    Timer {
        id: bluetoothScanTimeoutTimer
        interval: 10000
        repeat: false
        onTriggered: root.stopBluetoothScan()
    }

    Process {
        id: bluetoothStopScanProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-bt-helper", "stop-scan"]
    }

    Process {
        id: bluetoothActionProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-bt-helper", root.bluetoothAction, root.bluetoothAddress]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const result = JSON.parse(text.trim())
                    root.bluetoothMessage = result.status === "ok" ? "Done" : (result.message || "Bluetooth action failed")
                } catch (error) {
                    root.bluetoothMessage = "Bluetooth action failed"
                }
            }
        }
        onExited: {
            root.bluetoothConnectingAddress = ""
            bluetoothProcess.running = true
        }
    }

    Timer {
        id: bluetoothRefreshTimer
        interval: 1500
        running: root.bluetoothScanning && root.bluetoothEnabled
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!bluetoothProcess.running)
                bluetoothProcess.running = true
        }
    }

    Process {
        id: audioSinksProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-audio-helper", "sinks"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.audioSinks = JSON.parse(text.trim()) } catch (error) { root.audioSinks = [] }
            }
        }
    }

    Process {
        id: audioAppsProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-audio-helper", "apps"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.audioApps = JSON.parse(text.trim()) } catch (error) { root.audioApps = [] }
            }
        }
    }

    Process {
        id: audioSourcesProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-audio-helper", "sources"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.audioSources = JSON.parse(text.trim()) } catch (error) { root.audioSources = [] }
            }
        }
    }

    Process {
        id: audioSinkSelectProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-audio-helper", "set", root.audioSinkId]
        onExited: {
            audioSinksProcess.running = true
            volumeProcess.running = true
        }
    }

    Process {
        id: audioSourceSelectProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-audio-helper", "set-input", root.audioSourceId]
        onExited: audioSourcesProcess.running = true
    }

    Process {
        id: audioControlProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-audio-helper", "volume", root.audioControlId, String(root.audioControlVolume)]
        onExited: {
            audioSinksProcess.running = true
            audioSourcesProcess.running = true
        }
    }

    Process {
        id: audioAppVolumeProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-audio-helper", "app-volume", root.audioControlId, String(root.audioControlVolume)]
        onExited: audioAppsProcess.running = true
    }

    function registerPanel(name, panel) {
        const next = Object.assign({}, panels)
        next[name] = panel
        panels = next
    }

    function unregisterPanel(name) {
        const next = Object.assign({}, panels)
        delete next[name]
        panels = next
    }

    function panelFor(screenName) {
        if (screenName && screenName !== "all" && panels[screenName])
            return panels[screenName]

        const names = Object.keys(panels)
        return names.length ? panels[names[0]] : null
    }

    function soloistDrawerFor(screenName) {
        if (screenName && screenName !== "all" && soloistDrawers[screenName])
            return soloistDrawers[screenName]
        const names = Object.keys(soloistDrawers)
        return names.length ? soloistDrawers[names[0]] : null
    }

    function returnToMainMenu(panel) {
        if (panel.bluetoothMenu)
            stopBluetoothScan()
        panel.wifiMenu = false
        panel.bluetoothMenu = false
        panel.audioMenu = false
        panel.controlsMenu = false
    }

    function handleEscape(panel) {
        if (panel.wifiMenu || panel.bluetoothMenu || panel.audioMenu || panel.controlsMenu)
            returnToMainMenu(panel)
        else
            panel.expanded = false
    }

    IpcHandler {
        target: "island"

        function toggle(screenName: string): string {
            const panel = root.panelFor(screenName)
            if (!panel)
                return "unavailable"
            panel.expanded = !panel.expanded
            return panel.expanded ? "expanded" : "collapsed"
        }

        function open(screenName: string): string {
            const panel = root.panelFor(screenName)
            if (!panel)
                return "unavailable"
            panel.expanded = true
            return "expanded"
        }

        function close(screenName: string): string {
            const panel = root.panelFor(screenName)
            if (!panel)
                return "unavailable"
            panel.expanded = false
            return "collapsed"
        }

        function state(screenName: string): string {
            const panel = root.panelFor(screenName)
            if (!panel)
                return "unavailable"
            return JSON.stringify({ screen: panel.modelData.name, expanded: panel.expanded })
        }
    }

    IpcHandler {
        target: "soloist"

        function toggle(screenName: string): string {
            const drawer = root.soloistDrawerFor(screenName)
            if (!drawer) return "unavailable"
            if (drawer.open) {
                drawer.dismiss()
                return "hidden"
            }
            drawer.compact = false
            drawer.open = true
            return "expanded"
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: soloistDrawer
            required property var modelData
            property bool open: false
            property bool compact: false
            property bool theater: false
            property bool settingsOpen: false

            function dismiss() {
                open = false
                theater = false
            }

            Component.onCompleted: {
                const next = Object.assign({}, root.soloistDrawers)
                next[modelData.name] = soloistDrawer
                root.soloistDrawers = next
            }
            Component.onDestruction: {
                const next = Object.assign({}, root.soloistDrawers)
                delete next[modelData.name]
                root.soloistDrawers = next
            }

            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            implicitWidth: screen.width
            implicitHeight: screen.height
            color: "transparent"
            aboveWindows: true
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "soloist-island"
            WlrLayershell.keyboardFocus: open && !compact ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
            mask: Region { item: drawer }

            HyprlandFocusGrab {
                windows: [soloistDrawer]
                active: soloistDrawer.open
                onCleared: soloistDrawer.dismiss()
            }

            FocusScope {
                anchors.fill: parent
                focus: soloistDrawer.open && !soloistDrawer.compact
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Print) {
                        root.capturePlayer()
                        event.accepted = true
                    }
                }
                Keys.onEscapePressed: {
                    if (soloistDrawer.theater)
                        soloistDrawer.theater = false
                    else
                        soloistDrawer.open = false
                }
            }

            Process {
                id: cavaProcess
                command: ["cava", "-p", Quickshell.env("HOME") + "/.config/cava/dynamic-island.conf"]
                running: soloistDrawer.open
                stdout: SplitParser {
                    onRead: frame => root.applyCavaFrame(frame)
                }
                onExited: code => {
                    if (soloistDrawer.open && code !== 0)
                        cavaProcess.running = true
                }
            }

            Rectangle {
                id: drawer
                readonly property real islandClearance: parent.width / 2 + 280
                readonly property real maxDrawerWidth: Math.max(320, parent.width - islandClearance - 20)
                readonly property int waybarClearance: 58
                width: soloistDrawer.compact ? Math.min(432, maxDrawerWidth) : Math.min(720, maxDrawerWidth)
                height: soloistDrawer.compact ? 134 : parent.height - y - waybarClearance
                x: soloistDrawer.open ? parent.width - width - 20 : parent.width + 20
                y: soloistDrawer.compact ? 18 : 12
                radius: 38
                color: root.base
                opacity: 0.95
                scale: soloistDrawer.compact ? 0.96 : 1
                transformOrigin: Item.TopRight
                border.color: "#20f1f1f1"
                border.width: 1
                clip: true
                Behavior on x { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
                Behavior on width { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
                Behavior on height { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
                Behavior on y { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
                Behavior on radius { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

                ColumnLayout {
                    visible: !soloistDrawer.theater && !soloistDrawer.settingsOpen
                    opacity: soloistDrawer.compact ? 0 : 1
                    anchors.fill: parent
                    anchors.leftMargin: 28
                    anchors.rightMargin: 28
                    anchors.topMargin: 170
                    anchors.bottomMargin: 64
                    spacing: 14
                    Behavior on opacity { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 28
                        Item { Layout.fillWidth: true }
                        Text { text: root.musicSource === "local" ? "LOCAL" : "SPOTIFY"; color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10; font.weight: Font.DemiBold }
                        Button {
                            id: playLikedButton
                            visible: root.musicSource === "spotify" && root.soloistTab === 5
                            Layout.preferredHeight: 28
                            leftPadding: 12
                            rightPadding: 12
                            text: (root.soloistShuffle ? "󰒝 " : "󰐊 ") + "Favoritas"
                            onClicked: root.playLikedSongs()
                            contentItem: Text {
                                text: playLikedButton.text
                                color: root.foreground
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                radius: 14
                                color: root.surface
                                border.width: playLikedButton.hovered ? 1 : 0
                                border.color: root.mutedForeground
                            }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 44; radius: 14; color: root.surface
                        RowLayout { anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 10
                            Text { text: "󰍉"; color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 18 }
                            TextField { Layout.fillWidth: true; placeholderText: root.musicSource === "local" && root.soloistTab === 1 ? "Buscar en tu música" : "Buscar en Spotify"; placeholderTextColor: root.mutedForeground; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; onAccepted: { if (root.musicSource === "local" && root.soloistTab === 1) { root.localFolderPath = ""; root.localFolderName = ""; root.localSearchActive = true; root.runLocal("search", [text]) } else { root.soloistTab = 0; root.searchSpotify(text) } } background: Item {} }
                        }
                    }
                    Row {
                        visible: root.soloistTab === 1
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 6
                        Repeater {
                            model: [["Spotify", "spotify"], ["Local", "local"]]
                            delegate: Rectangle {
                                required property var modelData
                                width: sourceLabel.implicitWidth + 26; height: 30; radius: 15
                                color: root.musicSource === modelData[1] ? root.accent : root.surface
                                Text { id: sourceLabel; anchors.centerIn: parent; text: modelData[0]; color: root.musicSource === modelData[1] ? root.accentForeground : root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; font.weight: Font.DemiBold }
                                MouseArea { anchors.fill: parent; onClicked: { if (modelData[1] === "local") root.openLocalLibrary(); else { root.musicSource = "spotify"; root.selectedPlaylistUri = ""; root.selectedPlaylistName = ""; spotifyPlaylistProcess.running = true } } }
                            }
                        }
                    }
                    Text { Layout.fillWidth: true; visible: root.musicSource === "local" && root.soloistTab === 1 && root.localMessage !== ""; text: root.localMessage; color: "#f9e2af"; font.pixelSize: 10; wrapMode: Text.Wrap }
                    RowLayout {
                        visible: false
                        Layout.fillWidth: true
                        Text { text: "Soloist"; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 20; font.weight: Font.DemiBold }
                        Text { text: root.soloistConnected ? (root.soloistPlaying ? "LIVE" : "PAUSED") : "OFFLINE"; color: root.soloistConnected ? root.accent : "#f9e2af"; font.pixelSize: 10; font.family: "JetBrainsMono Nerd Font" }
                        Item { Layout.fillWidth: true }
                        Text { text: "󰍜"; color: root.mutedForeground; font.pixelSize: 18; MouseArea { anchors.fill: parent; onClicked: soloistDrawer.open = false } }
                    }
                    RowLayout {
                        visible: false
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        Layout.minimumHeight: 42
                        Layout.maximumHeight: 42
                        spacing: 6
                        Repeater {
                            model: ["Buscar", "Playlists", "Cola"]
                            delegate: Rectangle {
                                required property int index
                                Layout.fillWidth: true
                                Layout.fillHeight: false
                                Layout.preferredHeight: 42
                                radius: 10
                                color: root.soloistTab === index ? root.accent : root.surface
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData
                                    color: root.soloistTab === index ? root.accentForeground : root.mutedForeground
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                }
                                MouseArea { anchors.fill: parent; onClicked: { root.soloistTab = index; if (index === 1) { root.selectedPlaylistUri = ""; root.selectedPlaylistName = ""; spotifyPlaylistProcess.running = true } if (index === 2) root.soloistCommand("get_queue", { limit: 20 }) } }
                            }
                        }
                    }
                    Text { Layout.fillWidth: true; visible: root.musicSource === "spotify" && (root.spotifyReconnecting || root.soloistLoginFailed || (root.spotifyMessage !== "" && (root.spotifyReconnectNeeded || root.soloistTab < 2))); text: root.spotifyReconnecting ? "Completa la autorización en el navegador." : (root.soloistLoginFailed ? "El reproductor necesita autenticación. Pulsa Reconectar Spotify." : root.spotifyMessage); color: "#f9e2af"; font.pixelSize: 10; wrapMode: Text.Wrap }
                    Text { Layout.fillWidth: true; visible: root.soloistTab === 1 && root.selectedPlaylistName !== ""; text: root.selectedPlaylistName; color: root.foreground; font.pixelSize: 13; font.weight: Font.DemiBold }
                    Item {
                        visible: root.soloistTab === 4
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 14
                            Text { text: "Tu música"; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 20; font.weight: Font.DemiBold }
                            Row {
                                spacing: 6
                                Repeater {
                                    model: [["short_term", "4 semanas"], ["medium_term", "6 meses"], ["long_term", "1 año"]]
                                    delegate: Rectangle {
                                        required property var modelData
                                        width: rangeLabel.implicitWidth + 20; height: 30; radius: 15
                                        color: root.spotifyHomeRange === modelData[0] ? root.accent : root.surface
                                        Text { id: rangeLabel; anchors.centerIn: parent; text: modelData[1]; color: root.spotifyHomeRange === modelData[0] ? root.accentForeground : root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10; font.weight: Font.DemiBold }
                                        MouseArea { anchors.fill: parent; onClicked: { root.spotifyHomeRange = modelData[0]; root.refreshSpotifyHome() } }
                                    }
                                }
                            }
                            Text { text: "Artistas top"; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 13; font.weight: Font.DemiBold }
                            ListView {
                                Layout.fillWidth: true; Layout.preferredHeight: 142
                                orientation: ListView.Horizontal; spacing: 12; clip: true
                                model: root.spotifyTopArtists
                                delegate: Rectangle {
                                    required property var modelData
                                    width: 106; height: 138; radius: 16; color: root.surface
                                    Rectangle { anchors.top: parent.top; anchors.topMargin: 10; anchors.horizontalCenter: parent.horizontalCenter; width: 86; height: 86; radius: 14; color: root.surfaceHover; clip: true
                                        Image { anchors.fill: parent; source: ((modelData.images || [])[0] || {}).url || ""; fillMode: Image.PreserveAspectCrop }
                                    }
                                    Text { anchors.top: parent.top; anchors.topMargin: 106; anchors.horizontalCenter: parent.horizontalCenter; width: parent.width - 14; text: modelData.name || "Artista"; horizontalAlignment: Text.AlignHCenter; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10; maximumLineCount: 2; wrapMode: Text.Wrap; elide: Text.ElideRight }
                                }
                            }
                            Text { text: "Canciones top"; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 13; font.weight: Font.DemiBold }
                            ListView {
                                Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 4
                                model: root.spotifyTopTracks
                                delegate: Rectangle {
                                    required property int index
                                    required property var modelData
                                    width: ListView.view.width; height: 68; radius: 14; color: root.surface
                                    Text { anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter; text: index + 1; color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
                                    Rectangle { anchors.left: parent.left; anchors.leftMargin: 36; anchors.verticalCenter: parent.verticalCenter; width: 48; height: 48; radius: 9; color: root.surfaceHover; clip: true
                                        Image { anchors.fill: parent; source: ((modelData.album || {}).images || [])[0] ? modelData.album.images[0].url : ""; fillMode: Image.PreserveAspectCrop }
                                    }
                                    Column { anchors.left: parent.left; anchors.leftMargin: 96; anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter; spacing: 3
                                        Text { width: parent.width; text: modelData.name || "Sin título"; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; font.weight: Font.DemiBold; elide: Text.ElideRight }
                                        Text { width: parent.width; text: (modelData.artists || []).map(artist => artist.name).join(" · "); color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10; elide: Text.ElideRight }
                                    }
                                    MouseArea { anchors.fill: parent; onClicked: root.requestSpotifyPlay(modelData.uri || "", modelData.name || "canción") }
                                }
                            }
                        }
                    }
                    Item {
                        visible: root.soloistTab === 3
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 8
                            Text {
                                Layout.fillWidth: true
                                text: root.lyricsStatus
                                color: root.mutedForeground
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 10
                            }
                            ListView {
                                id: lyricsList
                                visible: root.lyricLines.length > 0
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true
                                spacing: 11
                                model: root.lyricLines
                                delegate: Text {
                                    required property int index
                                    required property var modelData
                                    width: ListView.view.width
                                    property bool current: root.soloistPositionMs / 1000 >= modelData.time
                                        && (index === root.lyricLines.length - 1 || root.soloistPositionMs / 1000 < root.lyricLines[index + 1].time)
                                    text: modelData.text
                                    color: current ? root.foreground : root.mutedForeground
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: current ? 15 : 12
                                    font.weight: current ? Font.DemiBold : Font.Normal
                                    wrapMode: Text.Wrap
                                    Behavior on color { ColorAnimation { duration: 160 } }
                                    Behavior on font.pixelSize { NumberAnimation { duration: 160 } }
                                }
                            }
                            Text {
                                visible: root.lyricLines.length === 0 && root.plainLyrics !== ""
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                text: root.plainLyrics
                                color: root.foreground
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 12
                                wrapMode: Text.Wrap
                            }
                        }
                    }
                    RowLayout {
                        visible: root.musicSource === "local" && root.soloistTab === 1
                        Layout.fillWidth: true
                        Layout.preferredHeight: 28
                        Text {
                            text: root.localSearchActive ? "󰅖  Resultados locales" : (root.localFolderPath === "" ? "Carpetas locales" : "󰅖  " + root.localFolderName)
                            color: root.foreground
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                            MouseArea { anchors.fill: parent; enabled: root.localFolderPath !== "" || root.localSearchActive; onClicked: root.openLocalLibrary() }
                        }
                        Text {
                            visible: root.localFolderPath !== ""
                            text: "󰐊"
                            color: root.accent
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 18
                            MouseArea { anchors.fill: parent; onClicked: root.runLocal("play-folder", [root.localFolderPath]) }
                        }
                    }
                    ListView {
                        id: libraryList
                        visible: (root.musicSource === "local" && root.soloistTab === 1) || (root.soloistTab !== 3 && root.soloistTab !== 4)
                        Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 6
                        model: root.musicSource === "local" && root.soloistTab === 1 ? (root.localFolderPath === "" && !root.localSearchActive ? root.localFolders : root.localItems) : (root.soloistTab === 0 ? root.spotifySearchResults : (root.soloistTab === 1 ? (root.selectedPlaylistUri === "" ? root.spotifyPlaylists : root.spotifyPlaylistTracks) : (root.soloistTab === 2 ? root.soloistQueue : (root.soloistTab === 5 ? root.spotifyLikedTracks : []))))
                        delegate: Rectangle {
                            required property var modelData
                            width: ListView.view.width; height: 88; radius: 14; color: root.surface
                            property string artworkUrl: root.musicSource === "local" && root.soloistTab === 1
                                ? String(modelData.art || "")
                                : (modelData.art || ((modelData.images || [])[0] || {}).url || (((modelData.album || {}).images || [])[0] || {}).url || ((((modelData.item || {}).album || {}).images || [])[0] || {}).url || (((((modelData.item || {}).decorations || {}).visual_identity || {}).cover || []).slice(-1)[0] || {}).url || "")
                            property string artistName: {
                                if (root.musicSource === "local")
                                    return String(modelData.artist || "")
                                const track = modelData.item || modelData
                                return (track.artists || track.creators || []).map(artist => artist.name || ((artist.decorations || {}).identity || {}).name || "").filter(Boolean).join(" · ")
                            }
                            Rectangle {
                                anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; anchors.leftMargin: 8
                                width: 64; height: 64; radius: 10; clip: true; color: root.background
                                Image {
                                    anchors.fill: parent
                                    source: parent.parent.artworkUrl
                                    asynchronous: root.musicSource === "local"
                                    cache: true
                                    fillMode: Image.PreserveAspectCrop
                                    visible: status === Image.Ready
                                }
                            }
                            Column {
                                anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                                anchors.leftMargin: 84; anchors.rightMargin: rowActions.visible ? rowActions.width + 18 : 10
                                spacing: 3
                                Text { width: parent.width; text: modelData.title || modelData.name || (modelData.item || {}).name || ((modelData.decorations || {}).identity || {}).name || ((((modelData.item || {}).decorations || {}).identity || {}).name || "Sin título"); color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; font.weight: Font.DemiBold; elide: Text.ElideRight }
                                Text { visible: text !== ""; width: parent.width; text: parent.parent.artistName; color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10; elide: Text.ElideRight }
                            }
                            Row {
                                id: rowActions
                                anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter; spacing: 9
                                visible: !(root.musicSource === "local" && root.soloistTab === 1) && rowHover.hovered && (root.soloistTab === 0 || root.soloistTab === 5 || root.selectedPlaylistUri !== "" || (root.soloistTab === 1 && root.selectedPlaylistUri === ""))
                                Text {
                                    visible: root.soloistTab === 1 && root.selectedPlaylistUri === ""
                                    text: root.soloistShuffle ? "󰒝" : "󰐊"; color: root.accent; font.family: "JetBrainsMono Nerd Font"
                                    scale: playlistPlayHover.pressed ? 0.92 : (playlistPlayHover.containsMouse ? 1.18 : 1)
                                    Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                                    MouseArea { id: playlistPlayHover; anchors.fill: parent; hoverEnabled: true; onClicked: root.playPlaylist(modelData.uri || "", modelData.name || "playlist") }
                                }
                                Text {
                                    visible: !(root.soloistTab === 1 && root.selectedPlaylistUri === "")
                                    text: root.isLiked(root.trackUri(modelData)) ? "󰋑" : "󰋕"; color: root.isLiked(root.trackUri(modelData)) ? root.accent : root.foreground; font.family: "JetBrainsMono Nerd Font"
                                    scale: rowLikeHover.pressed ? 0.92 : (rowLikeHover.containsMouse ? 1.18 : 1)
                                    Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                                    MouseArea { id: rowLikeHover; anchors.fill: parent; hoverEnabled: true; onClicked: root.toggleLiked(modelData.uri || (modelData.item || {}).uri) }
                                }
                                Text {
                                    visible: !(root.soloistTab === 1 && root.selectedPlaylistUri === "")
                                    text: "󰝚"; color: root.foreground; font.family: "JetBrainsMono Nerd Font"
                                    scale: rowPlaylistHover.pressed ? 0.92 : (rowPlaylistHover.containsMouse ? 1.18 : 1)
                                    Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                                    MouseArea { id: rowPlaylistHover; anchors.fill: parent; hoverEnabled: true; onClicked: { root.pendingTrackUri = modelData.uri || (modelData.item || {}).uri; root.soloistTab = 1; spotifyPlaylistProcess.running = true } }
                                }
                                Text {
                                    visible: !(root.soloistTab === 1 && root.selectedPlaylistUri === "")
                                    text: "󰉹"; color: root.foreground; font.family: "JetBrainsMono Nerd Font"
                                    scale: rowQueueHover.pressed ? 0.92 : (rowQueueHover.containsMouse ? 1.18 : 1)
                                    Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                                    MouseArea { id: rowQueueHover; anchors.fill: parent; hoverEnabled: true; onClicked: { root.soloistCommand("add_to_queue", { uri: modelData.uri || (modelData.item || {}).uri }); root.showSoloistToast("Añadida a la cola") } }
                                }
                            }
                            Text {
                                visible: root.musicSource === "local" && root.soloistTab === 1 && modelData.type === "folder" && rowHover.hovered
                                anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                text: "󰐊"; color: root.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 19
                                MouseArea { anchors.fill: parent; onClicked: root.runLocal("play-folder", [modelData.path]) }
                            }
                            HoverHandler { id: rowHover }
                            MouseArea { anchors.fill: parent; z: -1; onClicked: { if (root.musicSource === "local" && root.soloistTab === 1) { if (modelData.type === "folder") root.openLocalFolder(modelData); else root.runLocal("play-file-shuffled", [modelData.file]) } else if (root.soloistTab === 1 && root.selectedPlaylistUri === "") root.openPlaylist(modelData); else root.requestSpotifyPlay(modelData.uri || (modelData.item || {}).uri || "", modelData.title || modelData.name || ((modelData.item || {}).name || "canción")) } }
                        }
                        WheelHandler {
                            onWheel: event => {
                                const delta = event.pixelDelta.y !== 0 ? event.pixelDelta.y : event.angleDelta.y
                                libraryList.contentY = Math.max(0, Math.min(libraryList.contentHeight - libraryList.height, libraryList.contentY - delta * 1.5))
                            }
                        }
                    }
                }
                Rectangle {
                    id: bottomVisualizer
                    visible: !soloistDrawer.theater
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: soloistDrawer.compact ? 0 : 28
                    y: soloistDrawer.compact ? 0 : 28
                    height: soloistDrawer.compact ? parent.height : 140
                    radius: soloistDrawer.compact ? drawer.radius : 24
                    color: root.surface
                    clip: true
                    z: 4
                    Behavior on y { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
                    Behavior on height { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (soloistDrawer.compact)
                                soloistDrawer.compact = false
                            else
                                soloistDrawer.theater = true
                        }
                    }

                    Image {
                        id: dockCover
                        anchors.left: parent.left
                        anchors.leftMargin: 22
                        anchors.top: parent.top
                        anchors.topMargin: 22
                        width: 88
                        height: 88
                        source: root.playerArtUrl
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    Rectangle {
                        anchors.fill: dockCover
                        visible: dockCover.status !== Image.Ready
                        radius: 16
                        color: root.surfaceHover
                        Text { anchors.centerIn: parent; text: "󰎆"; color: root.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 22 }
                    }
                    Column {
                        anchors.left: dockCover.right
                        anchors.leftMargin: 20
                        anchors.right: dockCompact.left
                        anchors.rightMargin: 14
                        anchors.verticalCenter: dockCover.verticalCenter
                        spacing: 6
                        Text { width: parent.width; text: root.playerTitle; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 18; font.weight: Font.DemiBold; elide: Text.ElideRight }
                        Text { width: parent.width; text: root.playerArtist; color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 14; elide: Text.ElideRight }
                    }
                    Rectangle {
                        id: dockPlay
                        anchors.right: dockNext.left
                        anchors.rightMargin: 10
                        anchors.verticalCenter: dockCover.verticalCenter
                        width: 58
                        height: 58
                        radius: 29
                        color: root.accent
                        scale: dockPlayHover.pressed ? 0.93 : (dockPlayHover.containsMouse ? 1.08 : 1)
                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: root.playerPlaying ? 0 : 2; text: root.playerPlaying ? "󰏤" : "󰐊"; color: root.accentForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 24 }
                        MouseArea { id: dockPlayHover; anchors.fill: parent; hoverEnabled: true; onClicked: root.playerControl("toggle") }
                    }
                    Text {
                        id: dockPrevious
                        anchors.right: dockPlay.left
                        anchors.rightMargin: 12
                        anchors.verticalCenter: dockCover.verticalCenter
                        text: "󰒮"
                        color: root.mutedForeground
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 24
                        scale: dockPreviousHover.pressed ? 0.9 : (dockPreviousHover.containsMouse ? 1.14 : 1)
                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        MouseArea { id: dockPreviousHover; anchors.fill: parent; hoverEnabled: true; onClicked: root.playerControl("prev") }
                    }
                    Text {
                        id: dockNext
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: dockCover.verticalCenter
                        text: "󰒭"
                        color: root.mutedForeground
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 24
                        scale: dockNextHover.pressed ? 0.9 : (dockNextHover.containsMouse ? 1.14 : 1)
                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        MouseArea { id: dockNextHover; anchors.fill: parent; hoverEnabled: true; onClicked: root.playerControl("next") }
                    }
                    Text {
                        id: dockShuffle
                        anchors.right: dockLike.left
                        anchors.rightMargin: 13
                        anchors.verticalCenter: dockCover.verticalCenter
                        text: "󰒝"
                        color: root.soloistShuffle ? root.accent : root.mutedForeground
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 19
                        scale: dockShuffleHover.pressed ? 0.9 : (dockShuffleHover.containsMouse ? 1.14 : 1)
                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        MouseArea { id: dockShuffleHover; anchors.fill: parent; hoverEnabled: true; onClicked: root.toggleShuffle() }
                    }
                    Text {
                        id: dockCompact
                        anchors.right: dockShuffle.left
                        anchors.rightMargin: 13
                        anchors.verticalCenter: dockCover.verticalCenter
                        text: soloistDrawer.compact ? "󰍜" : "󰍛"
                        color: root.mutedForeground
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 19
                        scale: dockCompactHover.pressed ? 0.9 : (dockCompactHover.containsMouse ? 1.14 : 1)
                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        MouseArea {
                            id: dockCompactHover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (soloistDrawer.compact) {
                                    soloistDrawer.open = false
                                } else {
                                    soloistDrawer.theater = false
                                    soloistDrawer.compact = true
                                }
                            }
                        }
                    }
                    Text {
                        id: dockLike
                        visible: root.playbackSource === "spotify"
                        anchors.right: dockPrevious.left
                        anchors.rightMargin: 14
                        anchors.verticalCenter: dockCover.verticalCenter
                        text: root.isLiked(root.soloistCurrentUri) ? "󰋑" : "󰋕"
                        color: root.isLiked(root.soloistCurrentUri) ? root.accent : root.mutedForeground
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 24
                        scale: dockLikeHover.pressed ? 0.9 : (dockLikeHover.containsMouse ? 1.14 : 1)
                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        MouseArea { id: dockLikeHover; anchors.fill: parent; hoverEnabled: true; onClicked: root.toggleLiked(root.soloistCurrentUri) }
                    }
                    Item {
                        id: spectrumStrip
                        visible: root.cavaSpectrum.length > 1
                        anchors.left: dockCover.right
                        anchors.leftMargin: 20
                        anchors.right: dockCompact.left
                        anchors.rightMargin: 12
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 32
                        height: 18
                        z: 1
                        Repeater {
                            model: root.cavaSpectrum
                            delegate: Rectangle {
                                required property int index
                                required property var modelData
                                width: Math.max(2, (spectrumStrip.width - Math.max(0, root.cavaSpectrum.length - 1) * 2.4) / Math.max(1, root.cavaSpectrum.length))
                                height: 4 + Number(modelData) * 14
                                x: index * (width + 2.4)
                                anchors.bottom: parent.bottom
                                radius: 2.4
                                color: root.accent
                                opacity: 0.78
                                Behavior on height { NumberAnimation { duration: 55; easing.type: Easing.OutCubic } }
                            }
                        }
                    }
                    Item {
                        id: dockProgress
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 19
                        anchors.rightMargin: 19
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 5
                        height: 14
                        z: 3
                        readonly property real progress: root.playerDurationMs > 0
                            ? Math.max(0, Math.min(1, (root.theaterSeeking ? root.theaterSeekPositionMs : root.playerPositionMs) / root.playerDurationMs))
                            : 0
                        function seekAt(x) {
                            if (root.playerDurationMs <= 0)
                                return
                            root.theaterSeekPositionMs = Math.round(Math.max(0, Math.min(1, x / width)) * root.playerDurationMs)
                        }
                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            height: 4
                            radius: 2
                            color: "#45ffffff"
                            Rectangle { width: parent.width * dockProgress.progress; height: parent.height; radius: parent.radius; color: root.accent }
                        }
                        Rectangle {
                            x: Math.max(0, Math.min(parent.width - width, parent.width * dockProgress.progress - width / 2))
                            anchors.verticalCenter: parent.verticalCenter
                            width: 9
                            height: 9
                            radius: 5
                            color: root.foreground
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPressed: mouse => { root.theaterSeeking = true; dockProgress.seekAt(mouse.x) }
                            onPositionChanged: mouse => { if (pressed) dockProgress.seekAt(mouse.x) }
                            onReleased: {
                                root.applyOptimisticSeek(root.theaterSeekPositionMs)
                                root.playerControl("seek", root.theaterSeekPositionMs)
                                root.theaterSeeking = false
                            }
                        }
                    }
                }
                Row {
                    id: musicBottomNav
                    visible: !soloistDrawer.theater && !soloistDrawer.compact
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 14
                    spacing: 12
                    z: 5
                    Repeater {
                        model: [["󰋁", 4], ["", 1], ["󰋑", 5]]
                        delegate: Rectangle {
                            required property var modelData
                            width: 48
                            height: 48
                            radius: 16
                            property int tab: modelData[1]
                            color: root.soloistTab === tab ? root.accent : "transparent"
                            scale: navHover.pressed ? 0.94 : (navHover.containsMouse ? 1.10 : 1)
                            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            Text {
                                anchors.centerIn: parent
                                text: modelData[0]
                                color: root.soloistTab === parent.tab ? root.accentForeground : root.mutedForeground
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 30
                            }
                            MouseArea {
                                id: navHover
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    soloistDrawer.settingsOpen = false
                                    root.soloistTab = parent.tab
                                    if (parent.tab === 1) {
                                        if (root.musicSource === "local") root.openLocalLibrary()
                                        else {
                                            root.selectedPlaylistUri = ""
                                            root.selectedPlaylistName = ""
                                            spotifyPlaylistProcess.running = true
                                        }
                                    } else if (parent.tab === 2) {
                                        root.soloistCommand("get_queue", { limit: 20 })
                                    } else if (parent.tab === 4) {
                                        root.musicSource = "spotify"
                                        root.refreshSpotifyHome()
                                    } else if (parent.tab === 5) {
                                        root.musicSource = "spotify"
                                        root.openLikedSongs()
                                    }
                                }
                            }
                        }
                    }
                }
                Rectangle {
                    id: settingsNavButton
                    visible: !soloistDrawer.theater && !soloistDrawer.compact
                    anchors.right: parent.right
                    anchors.rightMargin: 28
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 14
                    width: 38
                    height: 38
                    radius: 13
                    color: soloistDrawer.settingsOpen ? root.accent : root.surface
                    z: 5
                    Text {
                        anchors.centerIn: parent
                        text: "󰒓"
                        color: soloistDrawer.settingsOpen ? root.accentForeground : root.mutedForeground
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 20
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: soloistDrawer.settingsOpen = !soloistDrawer.settingsOpen
                    }
                }
                ColumnLayout {
                    visible: !soloistDrawer.theater && soloistDrawer.settingsOpen
                    anchors.fill: parent
                    anchors.leftMargin: 28
                    anchors.rightMargin: 28
                    anchors.topMargin: 170
                    anchors.bottomMargin: 64
                    spacing: 18
                    Text {
                        Layout.fillWidth: true
                        text: "Configuración"
                        color: root.foreground
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                    }
                    Button {
                        id: spotifyAuthButton
                        Layout.alignment: Qt.AlignLeft
                        enabled: !root.spotifyReconnecting
                        text: root.spotifyReconnecting ? "Autenticando…" : (root.spotifyReconnectNeeded || root.soloistLoginFailed ? "Reconectar Spotify" : "Autenticar Spotify")
                        onClicked: root.reconnectSpotify()
                        contentItem: Text {
                            text: spotifyAuthButton.text
                            color: (root.spotifyReconnectNeeded || root.soloistLoginFailed) && spotifyAuthButton.enabled ? root.accentForeground : root.foreground
                            opacity: spotifyAuthButton.enabled ? 1 : 0.65
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: 14
                            color: (root.spotifyReconnectNeeded || root.soloistLoginFailed) && spotifyAuthButton.enabled ? root.accent : root.surface
                            border.width: spotifyAuthButton.hovered ? 1 : 0
                            border.color: root.mutedForeground
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: root.muted ? "󰝟" : "󰕾"; color: root.muted ? root.mutedForeground : root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 18 }
                        Text { text: "Volumen"; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12 }
                        Slider {
                            id: settingsVolumeSlider
                            Layout.fillWidth: true
                            from: 0
                            to: 100
                            value: root.volume * 100
                            onMoved: {
                                root.volume = value / 100
                                root.muted = false
                                volumeApplyTimer.restart()
                            }
                        }
                        Text { text: Math.round(root.volume * 100) + "%"; color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
                    }
                    Item { Layout.fillHeight: true }
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 18
                    visible: root.soloistToast !== ""
                    width: toastText.implicitWidth + 32; height: 34; radius: 17
                    color: root.accent
                    z: 10
                    Text { id: toastText; anchors.centerIn: parent; text: root.soloistToast; color: root.accentForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10; font.weight: Font.DemiBold }
                    opacity: visible ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 160 } }
                }
                Rectangle {
                    id: theaterSurface
                    visible: soloistDrawer.theater
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 1
                    radius: drawer.radius - 1
                    color: root.base
                    clip: true
                    z: 20
                    opacity: visible ? 1 : 0
                    scale: visible ? 1 : 0.96
                    Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                    ClippingRectangle {
                        anchors.fill: parent
                        radius: theaterSurface.radius
                        color: root.base
                        Image {
                            anchors.fill: parent
                            source: root.playerArtUrl
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            opacity: status === Image.Ready ? 0.26 : 0
                        }
                        Rectangle {
                            anchors.fill: parent
                            color: "#d9111513"
                        }
                    }
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 26
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "󰅖"
                                color: root.foreground
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 22
                                scale: theaterCloseHover.pressed ? 0.9 : (theaterCloseHover.containsMouse ? 1.12 : 1)
                                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                MouseArea { id: theaterCloseHover; anchors.fill: parent; hoverEnabled: true; onClicked: soloistDrawer.theater = false }
                            }
                            Item { Layout.fillWidth: true }
                            Column {
                                Layout.alignment: Qt.AlignHCenter
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "REPRODUCIENDO"; color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 9; font.weight: Font.DemiBold }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: root.selectedPlaylistName || "Spotify Soloist"; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; font.weight: Font.DemiBold; elide: Text.ElideRight; width: 180; horizontalAlignment: Text.AlignHCenter }
                            }
                            Item { Layout.fillWidth: true }
                            Text { text: "󰭽"; color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 19 }
                        }

                        ClippingRectangle {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: Math.min(drawer.width - 52, 310)
                            Layout.preferredHeight: Layout.preferredWidth
                            radius: 16
                            color: root.surface
                            Image { id: theaterCover; anchors.fill: parent; source: root.playerArtUrl; fillMode: Image.PreserveAspectCrop; asynchronous: true; opacity: status === Image.Ready ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 260 } } }
                            Text { anchors.centerIn: parent; visible: theaterCover.status !== Image.Ready; text: "󰎆"; color: root.accent; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 50 }
                        }

                        Text { Layout.fillWidth: true; text: root.playerTitle; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 21; font.weight: Font.DemiBold; maximumLineCount: 2; elide: Text.ElideRight; wrapMode: Text.Wrap }
                        Text { Layout.fillWidth: true; text: root.playerArtist; color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 13; elide: Text.ElideRight }

                        Item {
                            id: theaterSeek
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            readonly property int displayedPositionMs: root.theaterSeeking ? root.theaterSeekPositionMs : root.playerPositionMs
                            readonly property real progress: root.playerDurationMs > 0 ? Math.max(0, Math.min(1, displayedPositionMs / root.playerDurationMs)) : 0
                            function seekAt(x) {
                                if (root.playerDurationMs <= 0)
                                    return
                                root.theaterSeekPositionMs = Math.round(Math.max(0, Math.min(1, x / width)) * root.playerDurationMs)
                            }
                            Rectangle {
                                anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                                height: 4; radius: 2; color: "#45ffffff"
                                Rectangle { width: parent.width * theaterSeek.progress; height: parent.height; radius: parent.radius; color: root.foreground }
                            }
                            Rectangle {
                                x: Math.max(0, Math.min(parent.width - width, parent.width * theaterSeek.progress - width / 2))
                                anchors.verticalCenter: parent.verticalCenter
                                width: 12; height: 12; radius: 6; color: root.foreground
                                scale: seekMouse.pressed ? 1.22 : (seekMouse.containsMouse ? 1.1 : 1)
                                Behavior on scale { NumberAnimation { duration: 100 } }
                            }
                            MouseArea {
                                id: seekMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onPressed: mouse => { root.theaterSeeking = true; theaterSeek.seekAt(mouse.x) }
                                onPositionChanged: mouse => { if (pressed) theaterSeek.seekAt(mouse.x) }
                                onReleased: {
                                    root.applyOptimisticSeek(root.theaterSeekPositionMs)
                                    root.playerControl("seek", root.theaterSeekPositionMs)
                                    root.theaterSeeking = false
                                }
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: root.playbackTime(theaterSeek.displayedPositionMs); color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
                            Item { Layout.fillWidth: true }
                            Text { text: root.playbackTime(root.playerDurationMs); color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
                        }

                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter
                            spacing: 28
                            Text {
                                text: "󰒝"; color: root.soloistShuffle ? root.accent : root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 22
                                scale: theaterShuffleHover.pressed ? 0.9 : (theaterShuffleHover.containsMouse ? 1.12 : 1)
                                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                MouseArea { id: theaterShuffleHover; anchors.fill: parent; hoverEnabled: true; onClicked: root.toggleShuffle() }
                            }
                            Text {
                                text: "󰒮"; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 28
                                scale: theaterPreviousHover.pressed ? 0.9 : (theaterPreviousHover.containsMouse ? 1.12 : 1)
                                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                MouseArea { id: theaterPreviousHover; anchors.fill: parent; hoverEnabled: true; onClicked: root.playerControl("prev") }
                            }
                            Rectangle {
                                width: 66; height: 66; radius: 33; color: root.foreground
                                scale: theaterPlayHover.pressed ? 0.93 : (theaterPlayHover.containsMouse ? 1.07 : 1)
                                Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: root.playerPlaying ? 0 : 3; text: root.playerPlaying ? "󰏤" : "󰐊"; color: root.accentForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 30 }
                                MouseArea { id: theaterPlayHover; anchors.fill: parent; hoverEnabled: true; onClicked: root.playerControl("toggle") }
                            }
                            Text {
                                text: "󰒭"; color: root.foreground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 28
                                scale: theaterNextHover.pressed ? 0.9 : (theaterNextHover.containsMouse ? 1.12 : 1)
                                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                MouseArea { id: theaterNextHover; anchors.fill: parent; hoverEnabled: true; onClicked: root.playerControl("next") }
                            }
                        }

                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter
                            spacing: 26
                            Text {
                                visible: root.playbackSource === "spotify"
                                text: root.isLiked(root.soloistCurrentUri) ? "󰋑" : "󰋕"; color: root.isLiked(root.soloistCurrentUri) ? root.accent : root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 20
                                scale: theaterLikeHover.pressed ? 0.9 : (theaterLikeHover.containsMouse ? 1.15 : 1)
                                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                MouseArea { id: theaterLikeHover; anchors.fill: parent; hoverEnabled: true; onClicked: root.toggleLiked(root.soloistCurrentUri) }
                            }
                            Text {
                                visible: root.playbackSource === "spotify"
                                text: "󰉹"; color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 20
                                scale: theaterQueueHover.pressed ? 0.9 : (theaterQueueHover.containsMouse ? 1.15 : 1)
                                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                MouseArea { id: theaterQueueHover; anchors.fill: parent; hoverEnabled: true; onClicked: { root.soloistCommand("add_to_queue", { uri: root.soloistCurrentUri }); root.showSoloistToast("Añadida a la cola") } }
                            }
                            Text {
                                visible: root.playbackSource === "spotify"
                                text: "󰯈"; color: root.mutedForeground; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 20
                                scale: theaterListHover.pressed ? 0.9 : (theaterListHover.containsMouse ? 1.15 : 1)
                                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                MouseArea { id: theaterListHover; anchors.fill: parent; hoverEnabled: true; onClicked: { soloistDrawer.theater = false; root.soloistTab = 2; root.soloistCommand("get_queue", { limit: 20 }) } }
                            }
                        }
                    }
                }
            }
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: panel
            required property var modelData

            property bool expanded: false
            property bool wifiMenu: false
            property bool bluetoothMenu: false
            property bool audioMenu: false
            property bool controlsMenu: false
            property int audioTab: 0

            Component.onCompleted: root.registerPanel(modelData.name, panel)
            Component.onDestruction: root.unregisterPanel(modelData.name)
            onExpandedChanged: {
                if (expanded) {
                    root.refreshWorkState()
                    root.refreshWallpaperAccent()
                } else
                    root.returnToMainMenu(panel)
            }
            onControlsMenuChanged: {
                if (controlsMenu)
                    root.refreshDisplayProfiles()
            }

            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            implicitWidth: screen.width
            implicitHeight: screen.height
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            aboveWindows: true
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "dotfiles-island"
            WlrLayershell.keyboardFocus: expanded ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

            mask: Region {
                item: island
                Region {
                    item: panel.expanded ? dismissArea : null
                    intersection: Intersection.Combine
                }
            }

            Item {
                id: dismissArea
                anchors.fill: parent
                visible: width > 1 || height > 1

                FocusScope {
                    anchors.fill: parent
                    focus: panel.expanded
                    Keys.onEscapePressed: root.handleEscape(panel)
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: panel.expanded = false
                }
            }

            Item {
                id: island
                anchors.horizontalCenter: parent.horizontalCenter
                readonly property bool sectionOpen: panel.wifiMenu || panel.bluetoothMenu || panel.audioMenu || panel.controlsMenu
                readonly property int expandedHeight: sectionOpen ? 640 : 94
                width: sectionOpen ? 600 : 332
                height: expandedHeight
                y: panel.expanded ? 24 : -height - 24
                visible: true
                opacity: panel.expanded ? 1 : 0

                Behavior on height { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                Behavior on y { NumberAnimation { duration: 340; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: 340; easing.type: Easing.OutCubic } }

                Rectangle {
                    anchors.fill: parent
                    radius: island.sectionOpen ? 28 : 47
                    color: "#f20a0a0a"
                    border.color: "#2affffff"
                    border.width: 1
                }

                Item {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    clip: true

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: panel.expanded = !panel.expanded
                    }

                    Row {
                        id: controlDock
                        z: 2
                        anchors {
                            top: parent.top
                            topMargin: 16
                            horizontalCenter: parent.horizontalCenter
                        }
                        visible: panel.expanded
                        spacing: 14

                        Repeater {
                            model: 4

                            delegate: Rectangle {
                                required property int index
                                readonly property bool selected: (index === 0 && panel.wifiMenu)
                                    || (index === 1 && panel.bluetoothMenu)
                                    || (index === 2 && panel.audioMenu)
                                    || (index === 3 && panel.controlsMenu)
                                readonly property string glyph: index === 0
                                    ? (root.wifiEnabled ? "󰖩" : "󰖪")
                                    : (index === 1 ? (root.bluetoothEnabled ? "󰂯" : "󰂲")
                                        : (index === 2 ? (root.muted ? "󰝟" : "󰕾") : "󰒓"))
                                width: 62
                                height: 62
                                radius: width / 2
                                color: (dockHover.containsMouse || selected) ? root.accent : "#1cffffff"
                                border.color: (dockHover.containsMouse || selected) ? root.accent : "#2affffff"
                                border.width: 1
                                scale: dockHover.pressed ? 0.9 : (dockHover.containsMouse ? 1.06 : 1)

                                Behavior on color { ColorAnimation { duration: 150 } }
                                Behavior on border.color { ColorAnimation { duration: 150 } }
                                Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                                Text {
                                    anchors.centerIn: parent
                                    text: parent.glyph
                                    color: (dockHover.containsMouse || selected) ? root.accentForeground : root.accent
                                    font.pixelSize: 24
                                    Behavior on color { ColorAnimation { duration: 150 } }
                                }

                                MouseArea {
                                    id: dockHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.returnToMainMenu(panel)
                                        if (index === 0) {
                                            panel.wifiMenu = true
                                            root.wifiMessage = ""
                                            wifiRescanProcess.running = true
                                        } else if (index === 1) {
                                            panel.bluetoothMenu = true
                                            root.bluetoothMessage = ""
                                            bluetoothProcess.running = true
                                        } else if (index === 2) {
                                            panel.audioMenu = true
                                            audioSinksProcess.running = true
                                            audioSourcesProcess.running = true
                                            audioAppsProcess.running = true
                                        } else {
                                            panel.controlsMenu = true
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Column {
                        anchors {
                            top: parent.top
                            topMargin: 104
                            left: parent.left
                            right: parent.right
                            leftMargin: 26
                            rightMargin: 26
                        }
                        visible: panel.expanded && panel.controlsMenu
                        spacing: 8

                        Text {
                            width: parent.width
                            text: "Configuración"
                            color: root.foreground
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                        }

                        Rectangle {
                            id: volumeCard
                            width: parent.width
                            height: 46
                            radius: 23
                            color: root.surface
                            clip: true
                            scale: volumeHover.containsMouse ? 1.02 : 1
                            transformOrigin: Item.Center
                            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            Rectangle { width: parent.width * root.volume; height: parent.height; radius: parent.radius; color: root.muted ? "#45ffffff" : root.accent }
                            Text { anchors.left: parent.left; anchors.leftMargin: 16; anchors.verticalCenter: parent.verticalCenter; text: root.muted ? "󰝟" : "󰕾"; color: root.muted ? root.mutedForeground : root.accentForeground; font.pixelSize: 18 }
                            MouseArea {
                                id: volumeHover
                                anchors.fill: parent
                                hoverEnabled: true
                                function setValue(x) {
                                    root.volume = Math.max(0, Math.min(1, x / width))
                                    root.muted = false
                                    volumeApplyTimer.restart()
                                }
                                onPressed: mouse => setValue(mouse.x)
                                onPositionChanged: mouse => {
                                    if (pressed) setValue(mouse.x)
                                }
                                onClicked: mouse => {
                                    if (mouse.x < 50) root.run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
                                    else root.run("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + Math.round(root.volume * 100) + "%")
                                }
                                onReleased: root.run("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + Math.round(root.volume * 100) + "%")
                            }
                        }

                        Rectangle {
                            id: brightnessCard
                            width: parent.width
                            height: 46
                            radius: 23
                            color: root.surface
                            clip: true
                            scale: brightnessHover.containsMouse ? 1.02 : 1
                            transformOrigin: Item.Center
                            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            Rectangle { width: parent.width * root.brightness; height: parent.height; radius: parent.radius; color: root.accent }
                            Text { anchors.left: parent.left; anchors.leftMargin: 16; anchors.verticalCenter: parent.verticalCenter; text: "󰃠"; color: root.accentForeground; font.pixelSize: 18 }
                            MouseArea {
                                id: brightnessHover
                                anchors.fill: parent
                                hoverEnabled: true
                                function setValue(x) {
                                    root.brightness = Math.max(0.05, Math.min(1, x / width))
                                }
                                onPressed: mouse => setValue(mouse.x)
                                onPositionChanged: mouse => {
                                    if (pressed) setValue(mouse.x)
                                }
                                onReleased: root.run("brightnessctl set " + Math.round(root.brightness * 100) + "%")
                            }
                        }

                        Rectangle {
                            id: workCard
                            width: parent.width
                            height: 46
                            radius: 23
                            color: root.workActive ? root.accent : root.surface
                            clip: true
                            scale: workCardHover.hovered ? 1.02 : 1
                            transformOrigin: Item.Center
                            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            HoverHandler { id: workCardHover }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 58
                                spacing: 10

                                Text {
                                    text: "󰥔"
                                    color: root.workActive ? root.accentForeground : root.mutedForeground
                                    font.pixelSize: 20
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        text: root.activeHabitName !== "" && !root.workActive
                                            ? "Tracking " + root.activeHabitName : "Work"
                                        color: root.workActive ? root.accentForeground : root.mutedForeground
                                        font.pixelSize: 12
                                        font.weight: Font.DemiBold
                                    }
                                    Text {
                                        text: root.workTodayDuration + " today"
                                        color: root.workActive ? root.accentForeground : root.mutedForeground
                                        opacity: root.workActive ? 0.65 : 1
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 10
                                    }
                                }
                            }

                            Rectangle {
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                anchors.right: parent.right
                                width: 46
                                radius: 23
                                color: root.workActive ? root.accent : root.surface
                                opacity: root.activeHabitName !== "" && !root.workActive ? 0.45 : 1
                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.top: parent.top
                                    anchors.bottom: parent.bottom
                                    width: 14
                                    color: parent.color
                                }
                                Text {
                                    anchors.centerIn: parent
                                    text: root.workActive ? "󰏤" : "󰐊"
                                    color: root.workActive ? root.accentForeground : root.foreground
                                    font.pixelSize: 18
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    enabled: !root.workActionPending && (root.workActive || root.activeHabitName === "")
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: root.toggleWork()
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            visible: root.workMessage !== ""
                            text: root.workMessage
                            color: "#f9e2af"
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }

                    }

                    Column {
                        anchors {
                            left: parent.left
                            right: parent.right
                            bottom: parent.bottom
                            leftMargin: 26
                            rightMargin: 26
                            bottomMargin: 22
                        }
                        visible: panel.expanded && panel.controlsMenu
                        spacing: 6

                        Text {
                            width: parent.width
                            text: "Pantallas conectadas · " + (root.displayMonitors.filter(monitor => monitor.active).map(monitor => monitor.name).join(" · ") || "ninguna")
                            color: root.mutedForeground
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }

                        Rectangle {
                            width: 332
                            height: 94
                            anchors.horizontalCenter: parent.horizontalCenter
                            radius: height / 2
                            color: "#1cffffff"
                            border.color: "#2affffff"
                            border.width: 1

                            Row {
                                anchors.centerIn: parent
                                spacing: 14

                                Repeater {
                                    model: ["laptop", "external", "extend", "mirror"]

                                    delegate: Rectangle {
                                        required property int index
                                        required property string modelData
                                        readonly property bool enabledProfile: index === 0 || root.displayOutput !== ""
                                        readonly property string profile: modelData
                                        readonly property bool active: root.displayProfile === profile
                                        readonly property string glyph: index === 0 ? "󰌢" : (index === 1 ? "󰍹" : (index === 2 ? "󰍺" : "󰍹"))
                                        width: 62
                                        height: 62
                                        radius: width / 2
                                        color: (displayProfileHover.containsMouse || active) ? root.accent : "#1cffffff"
                                        border.color: (displayProfileHover.containsMouse || active) ? root.accent : "#2affffff"
                                        border.width: 1
                                        opacity: enabledProfile ? 1 : 0.35
                                        scale: displayProfileHover.pressed ? 0.9 : (displayProfileHover.containsMouse ? 1.06 : 1)

                                        Behavior on color { ColorAnimation { duration: 150 } }
                                        Behavior on border.color { ColorAnimation { duration: 150 } }
                                        Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                                        Text {
                                            anchors.centerIn: parent
                                            text: parent.glyph
                                            color: (displayProfileHover.containsMouse || active) ? root.accentForeground : root.accent
                                            font.pixelSize: 23
                                        }
                                        MouseArea {
                                            id: displayProfileHover
                                            anchors.fill: parent
                                            enabled: parent.enabledProfile && !root.displayApplying
                                            hoverEnabled: true
                                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                            onClicked: root.applyDisplayProfile(parent.profile)
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            text: root.displayApplying ? "Aplicando perfil…" : (root.displayProfile === "laptop" ? "Solo laptop" : (root.displayProfile === "external" ? "Solo externa" : (root.displayProfile === "extend" ? "Pantallas extendidas" : (root.displayProfile === "mirror" ? "Pantallas duplicadas" : root.displayMessage))))
                            color: root.mutedForeground
                            font.pixelSize: 10
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 26
                        anchors.topMargin: 112
                        visible: panel.expanded && panel.wifiMenu
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Wi‑Fi networks"
                                color: root.foreground
                                font.pixelSize: 20
                                font.weight: Font.DemiBold
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: "󰑐"
                                color: root.accent
                                font.pixelSize: 18
                                scale: wifiRefreshHover.containsMouse ? 1.1 : 1
                                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                                MouseArea { id: wifiRefreshHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: wifiRescanProcess.running = true }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 48
                            radius: 12
                            color: root.wifiEnabled ? root.accent : root.surface
                            scale: wifiToggleHover.hovered ? 1.02 : 1
                            transformOrigin: Item.Center
                            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            HoverHandler { id: wifiToggleHover }
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                Text { text: root.wifiEnabled ? "󰖩" : "󰖪"; color: root.wifiEnabled ? root.accentForeground : root.accent; font.pixelSize: 18 }
                                Text { text: root.wifiEnabled ? (root.wifiName === "Disconnected" ? "Wi‑Fi enabled" : root.wifiName) : "Wi‑Fi off"; color: root.wifiEnabled ? root.accentForeground : root.foreground; font.pixelSize: 12; Layout.fillWidth: true; elide: Text.ElideRight }
                                Text { text: root.wifiEnabled ? "ON" : "OFF"; color: root.wifiEnabled ? root.accentForeground : root.mutedForeground; font.pixelSize: 11; font.weight: Font.Bold }
                            }
                            MouseArea { anchors.fill: parent; onClicked: root.toggleWifi() }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: root.wifiConnectSsid === "" ? 0 : 62
                            visible: root.wifiConnectSsid !== ""
                            radius: 12
                            color: root.surface
                            scale: wifiPasswordHover.hovered ? 1.02 : 1
                            transformOrigin: Item.Center
                            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            HoverHandler { id: wifiPasswordHover }
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                Text { text: root.wifiConnectSsid; color: root.foreground; font.pixelSize: 11; Layout.preferredWidth: 120; elide: Text.ElideRight }
                                TextInput {
                                    id: wifiPasswordInput
                                    Layout.fillWidth: true
                                    color: root.foreground
                                    font.pixelSize: 11
                                    echoMode: TextInput.Password
                                    onTextChanged: root.wifiConnectPassword = text
                                    onAccepted: {
                                        if (!wifiConnectProcess.running) {
                                            root.wifiConnectingSsid = root.wifiConnectSsid
                                            root.wifiMessage = "Connecting to " + root.wifiConnectSsid + "…"
                                            wifiConnectProcess.running = true
                                        }
                                    }
                                }
                                Text {
                                    text: root.wifiConnectingSsid === root.wifiConnectSsid ? "Connecting…" : "Connect"
                                    color: root.accent
                                    font.pixelSize: 11
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            if (!wifiConnectProcess.running) {
                                                root.wifiConnectingSsid = root.wifiConnectSsid
                                                root.wifiMessage = "Connecting to " + root.wifiConnectSsid + "…"
                                                wifiConnectProcess.running = true
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            visible: root.wifiMessage !== ""
                            text: root.wifiMessage
                            color: root.mutedForeground
                            font.pixelSize: 10
                            wrapMode: Text.WordWrap
                        }

                        Flickable {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            contentWidth: width
                            contentHeight: networkList.implicitHeight
                            clip: true
                            ColumnLayout {
                                id: networkList
                                width: parent.width
                                spacing: 6
                                Repeater {
                                    model: root.wifiNetworks
                                    delegate: Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 48
                                        radius: 12
                                        color: modelData.connected ? "#40f1f1f1" : root.surface
                                        scale: wifiRowHover.hovered ? 1.02 : 1
                                        transformOrigin: Item.Center
                                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                        HoverHandler { id: wifiRowHover }
                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 10
                                            Text { text: modelData.signal > 66 ? "󰤨" : (modelData.signal > 33 ? "󰤥" : "󰤟"); color: root.accent; font.pixelSize: 17 }
                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 1
                                                Text { text: modelData.ssid; color: root.foreground; font.pixelSize: 11; font.weight: modelData.connected ? Font.DemiBold : Font.Normal; Layout.fillWidth: true; elide: Text.ElideRight }
                                                Text { text: modelData.connected ? "Connected" : (modelData.saved ? "Saved" : modelData.security); color: root.mutedForeground; font.pixelSize: 9 }
                                            }
                                            Text {
                                                text: modelData.connected ? "Disconnect" : (root.wifiConnectingSsid === modelData.ssid ? "Connecting…" : "Connect")
                                                color: root.accent
                                                font.pixelSize: 10
                                                MouseArea {
                                                    anchors.fill: parent
                                                    onClicked: {
                                                        if (wifiConnectProcess.running)
                                                            return
                                                        if (modelData.connected) {
                                                            root.run("$HOME/.local/bin/notch-wifi-helper disconnect")
                                                        } else if (modelData.saved || modelData.security === "Open") {
                                                            root.wifiConnectSsid = modelData.ssid
                                                            root.wifiConnectPassword = ""
                                                            root.wifiConnectingSsid = modelData.ssid
                                                            root.wifiMessage = "Connecting to " + modelData.ssid + "…"
                                                            wifiConnectProcess.running = true
                                                        } else {
                                                            root.wifiConnectSsid = modelData.ssid
                                                            root.wifiMessage = "Enter the password and connect."
                                                            wifiPasswordInput.forceActiveFocus()
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                                Text { visible: root.wifiEnabled && root.wifiNetworks.length === 0; text: "No networks found. Use refresh."; color: "#aab3c2"; font.pixelSize: 11; Layout.alignment: Qt.AlignHCenter }
                            }
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 26
                        anchors.topMargin: 112
                        visible: panel.expanded && panel.audioMenu
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "󰓃  Audio devices"; color: root.foreground; font.pixelSize: 20; font.weight: Font.DemiBold }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: "󰑐"; color: root.accent; font.pixelSize: 18
                                scale: audioRefreshHover.containsMouse ? 1.1 : 1
                                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                                MouseArea { id: audioRefreshHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { audioSinksProcess.running = true; audioSourcesProcess.running = true; audioAppsProcess.running = true } }
                            }
                            Text {
                                text: "󰅖"; color: root.mutedForeground; font.pixelSize: 18
                                scale: audioCloseHover.containsMouse ? 1.1 : 1
                                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                                MouseArea { id: audioCloseHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: panel.audioMenu = false }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Repeater {
                                model: ["󰓃  Outputs", "󰍬  Inputs", "󰕾  Apps"]
                                delegate: Rectangle {
                                    required property int index
                                    property string tabLabel: index === 0 ? "󰓃  Outputs" : (index === 1 ? "󰍬  Inputs" : "󰕾  Apps")
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 34
                                    radius: 10
                                    color: panel.audioTab === index ? "#40f1f1f1" : root.surface
                                    scale: audioTabHover.hovered ? 1.02 : 1
                                    transformOrigin: Item.Center
                                    Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                    HoverHandler { id: audioTabHover }
                                    Text { anchors.centerIn: parent; text: tabLabel; color: panel.audioTab === index ? root.foreground : root.mutedForeground; font.pixelSize: 10; font.weight: Font.DemiBold }
                                    MouseArea { anchors.fill: parent; onClicked: panel.audioTab = index }
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: panel.audioTab === 0
                                ? "Output · " + root.activeAudioDeviceName(root.audioSinks)
                                : (panel.audioTab === 1
                                    ? "Input · " + root.activeAudioDeviceName(root.audioSources)
                                    : "Per-app audio sessions")
                            color: root.mutedForeground
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }

                        Flickable {
                            visible: panel.audioTab === 0
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            contentWidth: width
                            contentHeight: audioSinkList.implicitHeight
                            clip: true
                            ColumnLayout {
                                id: audioSinkList
                                width: parent.width
                                spacing: 6
                                Repeater {
                                    model: root.audioSinks
                                    delegate: Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 70
                                        radius: 12
                                        color: modelData.active ? "#28f1f1f1" : root.surface
                                        scale: audioSinkHover.hovered ? 1.02 : 1
                                        transformOrigin: Item.Center
                                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                        HoverHandler { id: audioSinkHover }
                                        border.width: 1
                                        border.color: modelData.active ? "#45f1f1f1" : "#16000000"
                                        Rectangle {
                                            width: 3
                                            height: parent.height - 18
                                            anchors.left: parent.left
                                            anchors.verticalCenter: parent.verticalCenter
                                            radius: 2
                                            color: root.accent
                                            visible: modelData.active
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: {
                                                if (!modelData.active) {
                                                    root.audioSinkId = modelData.id
                                                    audioSinkSelectProcess.running = true
                                                }
                                            }
                                        }
                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 16
                                            anchors.rightMargin: 12
                                            anchors.topMargin: 9
                                            anchors.bottomMargin: 8
                                            Text { text: modelData.icon; color: modelData.active ? root.accent : root.mutedForeground; font.pixelSize: 17 }
                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 2
                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    Text { text: modelData.name; color: root.foreground; font.pixelSize: 11; font.weight: modelData.active ? Font.DemiBold : Font.Normal; Layout.fillWidth: true; elide: Text.ElideRight }
                                                    Rectangle {
                                                        visible: modelData.active
                                                        Layout.preferredWidth: 48
                                                        Layout.preferredHeight: 18
                                                        radius: 9
                                                        color: "#24f1f1f1"
                                                        Text { anchors.centerIn: parent; text: "Default"; color: root.accent; font.pixelSize: 8; font.weight: Font.DemiBold }
                                                    }
                                                }
                                                Text { text: root.audioDeviceKind(modelData.name); color: root.mutedForeground; font.pixelSize: 9 }
                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 8
                                                    NeutralSlider {
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 16
                                                        from: 0
                                                        to: 150
                                                        value: modelData.volume
                                                        onMoved: {
                                                            root.audioControlId = modelData.id
                                                            root.audioControlVolume = Math.round(value)
                                                            audioControlProcess.running = true
                                                        }
                                                    }
                                                    Text { text: modelData.volume + "%"; color: root.mutedForeground; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font" }
                                                }
                                            }
                                            Text { text: modelData.active ? "󰄬" : "󰅂"; color: modelData.active ? root.accent : root.mutedForeground; font.pixelSize: 14 }
                                        }
                                    }
                                }
                                Text { visible: root.audioSinks.length === 0; text: "No output devices detected."; color: root.mutedForeground; font.pixelSize: 11; Layout.alignment: Qt.AlignHCenter }
                            }
                        }

                        Flickable {
                            visible: panel.audioTab === 1
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            contentWidth: width
                            contentHeight: audioSourceList.implicitHeight
                            clip: true
                            ColumnLayout {
                                id: audioSourceList
                                width: parent.width
                                spacing: 6
                                Repeater {
                                    model: root.audioSources
                                    delegate: Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 70
                                        radius: 12
                                        color: modelData.active ? "#28f1f1f1" : root.surface
                                        scale: audioSourceHover.hovered ? 1.02 : 1
                                        transformOrigin: Item.Center
                                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                        HoverHandler { id: audioSourceHover }
                                        border.width: 1
                                        border.color: modelData.active ? "#45f1f1f1" : "#16000000"
                                        Rectangle {
                                            width: 3
                                            height: parent.height - 18
                                            anchors.left: parent.left
                                            anchors.verticalCenter: parent.verticalCenter
                                            radius: 2
                                            color: root.accent
                                            visible: modelData.active
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: {
                                                if (!modelData.active) {
                                                    root.audioSourceId = modelData.id
                                                    audioSourceSelectProcess.running = true
                                                }
                                            }
                                        }
                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 16
                                            anchors.rightMargin: 12
                                            anchors.topMargin: 9
                                            anchors.bottomMargin: 8
                                            Text { text: modelData.icon; color: modelData.active ? root.accent : root.mutedForeground; font.pixelSize: 16 }
                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 2
                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    Text { text: modelData.name; color: root.foreground; font.pixelSize: 11; font.weight: modelData.active ? Font.DemiBold : Font.Normal; Layout.fillWidth: true; elide: Text.ElideRight }
                                                    Rectangle {
                                                        visible: modelData.active
                                                        Layout.preferredWidth: 48
                                                        Layout.preferredHeight: 18
                                                        radius: 9
                                                        color: "#24f1f1f1"
                                                        Text { anchors.centerIn: parent; text: "Default"; color: root.accent; font.pixelSize: 8; font.weight: Font.DemiBold }
                                                    }
                                                }
                                                Text { text: root.audioDeviceKind(modelData.name); color: root.mutedForeground; font.pixelSize: 9 }
                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 8
                                                    NeutralSlider {
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 16
                                                        from: 0
                                                        to: 150
                                                        value: modelData.volume
                                                        onMoved: {
                                                            root.audioControlId = modelData.id
                                                            root.audioControlVolume = Math.round(value)
                                                            audioControlProcess.running = true
                                                        }
                                                    }
                                                    Text { text: modelData.volume + "%"; color: root.mutedForeground; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font" }
                                                }
                                            }
                                            Text { text: modelData.active ? "󰄬" : "󰅂"; color: modelData.active ? root.accent : root.mutedForeground; font.pixelSize: 14 }
                                        }
                                    }
                                }
                                Text { visible: root.audioSources.length === 0; text: "No input devices detected."; color: root.mutedForeground; font.pixelSize: 11; Layout.alignment: Qt.AlignHCenter }
                            }
                        }

                        Flickable {
                            visible: panel.audioTab === 2
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            contentWidth: width
                            contentHeight: audioAppList.implicitHeight
                            clip: true
                            ColumnLayout {
                                id: audioAppList
                                width: parent.width
                                spacing: 6
                                Repeater {
                                    model: root.audioApps
                                    delegate: Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 70
                                        radius: 12
                                        color: modelData.muted ? root.surface : "#28f1f1f1"
                                        scale: audioAppHover.hovered ? 1.02 : 1
                                        transformOrigin: Item.Center
                                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                        HoverHandler { id: audioAppHover }
                                        border.width: 1
                                        border.color: modelData.muted ? "#16000000" : "#45f1f1f1"
                                        Rectangle {
                                            width: 3
                                            height: parent.height - 18
                                            anchors.left: parent.left
                                            anchors.verticalCenter: parent.verticalCenter
                                            radius: 2
                                            color: root.accent
                                            visible: !modelData.muted
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: root.run("$HOME/.local/bin/notch-audio-helper app-mute " + modelData.id)
                                        }
                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 16
                                            anchors.rightMargin: 12
                                            anchors.topMargin: 9
                                            anchors.bottomMargin: 8
                                            Text { text: modelData.muted ? "󰝟" : "󰕾"; color: modelData.muted ? root.mutedForeground : root.accent; font.pixelSize: 15 }
                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 2
                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    Text { text: modelData.name; color: root.foreground; font.pixelSize: 11; font.weight: modelData.muted ? Font.Normal : Font.DemiBold; Layout.fillWidth: true; elide: Text.ElideRight }
                                                    Rectangle {
                                                        Layout.preferredWidth: modelData.muted ? 42 : 36
                                                        Layout.preferredHeight: 18
                                                        radius: 9
                                                        color: modelData.muted ? "#16000000" : "#24f1f1f1"
                                                        Text { anchors.centerIn: parent; text: modelData.muted ? "Muted" : "Live"; color: modelData.muted ? root.mutedForeground : root.accent; font.pixelSize: 8; font.weight: Font.DemiBold }
                                                    }
                                                }
                                                Text { text: modelData.muted ? "Click to restore audio" : "Audio session"; color: root.mutedForeground; font.pixelSize: 9 }
                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 8
                                                    NeutralSlider {
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 16
                                                        from: 0
                                                        to: 150
                                                        value: modelData.volume
                                                        onMoved: {
                                                            root.audioControlId = modelData.id
                                                            root.audioControlVolume = Math.round(value)
                                                            audioAppVolumeProcess.running = true
                                                        }
                                                    }
                                                    Text { text: modelData.volume + "%"; color: root.mutedForeground; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font" }
                                                }
                                            }
                                            Text { text: modelData.muted ? "󰄱" : "󰄬"; color: modelData.muted ? root.mutedForeground : root.accent; font.pixelSize: 14 }
                                        }
                                    }
                                }
                                Text { visible: root.audioApps.length === 0; text: "No active audio apps."; color: root.mutedForeground; font.pixelSize: 11; Layout.alignment: Qt.AlignHCenter }
                            }
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 26
                        anchors.topMargin: 112
                        visible: panel.expanded && panel.bluetoothMenu
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "󰂯  Bluetooth devices"
                                color: root.foreground
                                font.pixelSize: 20
                                font.weight: Font.DemiBold
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: root.bluetoothScanning ? "󰑓" : "󰑐"
                                color: root.bluetoothEnabled ? root.accent : root.mutedForeground
                                font.pixelSize: 18
                                scale: bluetoothSearchHover.containsMouse ? 1.1 : 1
                                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                                MouseArea {
                                    id: bluetoothSearchHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: root.bluetoothEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    enabled: root.bluetoothEnabled
                                    onClicked: root.startBluetoothScan()
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 48
                            radius: 12
                            color: root.bluetoothEnabled ? root.accent : root.surface
                            scale: bluetoothToggleHover.hovered ? 1.02 : 1
                            transformOrigin: Item.Center
                            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            HoverHandler { id: bluetoothToggleHover }
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                Text { text: root.bluetoothEnabled ? "󰂯" : "󰂲"; color: root.bluetoothEnabled ? root.accentForeground : root.accent; font.pixelSize: 18 }
                                Text { text: root.bluetoothEnabled ? "Bluetooth enabled" : "Bluetooth off"; color: root.bluetoothEnabled ? root.accentForeground : root.foreground; font.pixelSize: 12; Layout.fillWidth: true }
                                Text { text: root.bluetoothEnabled ? "ON" : "OFF"; color: root.bluetoothEnabled ? root.accentForeground : root.mutedForeground; font.pixelSize: 11; font.weight: Font.Bold }
                            }
                            MouseArea { anchors.fill: parent; onClicked: root.toggleBluetooth() }
                        }

                        Text {
                            Layout.fillWidth: true
                            visible: root.bluetoothMessage !== ""
                            text: root.bluetoothMessage
                            color: root.mutedForeground
                            font.pixelSize: 10
                            wrapMode: Text.WordWrap
                        }

                        Flickable {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            contentWidth: width
                            contentHeight: bluetoothList.implicitHeight
                            clip: true
                            ColumnLayout {
                                id: bluetoothList
                                width: parent.width
                                spacing: 6
                                Repeater {
                                    model: root.bluetoothDevices
                                    delegate: Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 52
                                        radius: 12
                                        color: modelData.connected ? "#40f1f1f1" : root.surface
                                        scale: bluetoothRowHover.hovered ? 1.02 : 1
                                        transformOrigin: Item.Center
                                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                        HoverHandler { id: bluetoothRowHover }
                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 10
                                            Text { text: "󰂯"; color: root.accent; font.pixelSize: 17 }
                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 1
                                                Text { text: modelData.name; color: root.foreground; font.pixelSize: 11; font.weight: modelData.connected ? Font.DemiBold : Font.Normal; Layout.fillWidth: true; elide: Text.ElideRight }
                                                Text {
                                                    text: modelData.connected ? "Connected" : (modelData.paired ? "Paired" : "Pair in Blueman first")
                                                    color: root.mutedForeground
                                                    font.pixelSize: 9
                                                }
                                            }
                                            Text {
                                                text: modelData.connected ? "Disconnect" : (root.bluetoothConnectingAddress === modelData.address ? "Connecting…" : (modelData.paired ? "Connect" : "Blueman"))
                                                color: root.accent
                                                font.pixelSize: 10
                                                MouseArea {
                                                    anchors.fill: parent
                                                    onClicked: {
                                                        if (bluetoothActionProcess.running)
                                                            return
                                                        if (!modelData.paired) {
                                                            root.run("blueman-manager")
                                                            return
                                                        }
                                                        root.bluetoothAction = modelData.connected ? "disconnect" : "connect"
                                                        root.bluetoothAddress = modelData.address
                                                        if (!modelData.connected) {
                                                            root.bluetoothConnectingAddress = modelData.address
                                                            root.bluetoothMessage = "Connecting to " + modelData.name + "…"
                                                        }
                                                        bluetoothActionProcess.running = true
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                                Text {
                                    visible: root.bluetoothEnabled && root.bluetoothDevices.length === 0
                                    text: "No devices found. Turn on a device, then refresh."
                                    color: "#aab3c2"
                                    font.pixelSize: 11
                                    Layout.alignment: Qt.AlignHCenter
                                }
                                Text {
                                    visible: !root.bluetoothEnabled
                                    text: "Turn Bluetooth on to discover and manage devices."
                                    color: "#aab3c2"
                                    font.pixelSize: 11
                                    Layout.alignment: Qt.AlignHCenter
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
