// Minimal Dynamic Island proof of concept.
// Its top-edge silhouette and PanelWindow approach are adapted from
// https://github.com/rhythmcreative/hyprland (GPL-3.0-or-later).

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris

ShellRoot {
    id: root

    property var panels: ({})
    property string clockText: ""
    property string mediaStatus: "Stopped"
    property string mediaTitle: "Nothing playing"
    property string mediaArtist: "Open a player to begin"
    property string mediaArtUrl: ""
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
    property bool bluetoothEnabled: false
    property var bluetoothDevices: []
    property string bluetoothMessage: ""
    property string bluetoothAction: ""
    property string bluetoothAddress: ""
    property var audioSinks: []
    property var audioSources: []
    property var audioApps: []
    property var spectrum: []
    property string audioSinkId: ""
    property string audioSourceId: ""
    property string audioControlId: ""
    property int audioControlVolume: 0
    property int selectedPlayerId: -1
    readonly property color base: "#800a0a0a"
    readonly property color surface: "#d60e0e0e"
    readonly property color surfaceHover: "#e60e0e0e"
    readonly property color foreground: "#f1f1f1"
    readonly property color mutedForeground: "#94f1f1f1"
    readonly property color accent: "#d6d6d6"
    readonly property color accentAlt: "#b8b8b8"
    readonly property color accentForeground: "#0e0e0e"
    readonly property var players: Mpris.players.values
    readonly property var activePlayer: {
        for (const player of players) {
            if (player.uniqueId === selectedPlayerId)
                return player
        }
        for (const player of players) {
            if (player.playbackState === MprisPlaybackState.Playing)
                return player
        }
        return players.length > 0 ? players[0] : null
    }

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

    function updateClock() {
        clockText = Qt.formatDateTime(new Date(), "ddd · HH:mm")
    }

    Component.onCompleted: {
        updateClock()
        updateMedia()
    }

    onActivePlayerChanged: updateMedia()

    Connections {
        target: root.activePlayer
        ignoreUnknownSignals: true
        function onPlaybackStateChanged() { root.updateMedia() }
        function onTrackTitleChanged() { root.updateMedia() }
        function onTrackArtistChanged() { root.updateMedia() }
        function onTrackArtUrlChanged() { root.updateMedia() }
    }

    function updateMedia() {
        if (activePlayer) {
            mediaStatus = activePlayer.playbackState === MprisPlaybackState.Playing ? "Playing" : "Paused"
            mediaTitle = activePlayer.trackTitle || "Untitled"
            mediaArtist = activePlayer.trackArtist || "Unknown artist"
            mediaArtUrl = activePlayer.trackArtUrl || ""
        } else {
            mediaStatus = "Stopped"
            mediaTitle = "Nothing playing"
            mediaArtist = "Open a player to begin"
            mediaArtUrl = ""
        }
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
        onTriggered: root.updateClock()
    }

    Process {
        id: spectrumProcess
        command: ["cava", "-p", Quickshell.env("HOME") + "/.config/cava/dynamic-island.conf"]
        running: true
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: data => {
                const values = data.trim().split(";")
                    .map(value => Number(value))
                    .filter(value => Number.isFinite(value))
                if (values.length > 0)
                    root.spectrum = values
            }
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
        bluetoothPowerProcess.running = true
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            volumeProcess.running = true
            brightnessProcess.running = true
            wifiProcess.running = true
            bluetoothProcess.running = true
            audioSinksProcess.running = true
            audioSourcesProcess.running = true
            audioAppsProcess.running = true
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
        id: bluetoothPowerProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-bt-helper", "power", root.bluetoothEnabled ? "off" : "on"]
        onExited: bluetoothProcess.running = true
    }

    Process {
        id: bluetoothScanProcess
        command: [Quickshell.env("HOME") + "/.local/bin/notch-bt-helper", "scan"]
        onExited: bluetoothRefreshTimer.restart()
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
        onExited: bluetoothProcess.running = true
    }

    Timer {
        id: bluetoothRefreshTimer
        interval: 1800
        repeat: false
        onTriggered: bluetoothProcess.running = true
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

    function returnToMainMenu(panel) {
        panel.wifiMenu = false
        panel.bluetoothMenu = false
        panel.audioMenu = false
        panel.playerMenu = false
    }

    function handleEscape(panel) {
        if (panel.wifiMenu || panel.bluetoothMenu || panel.audioMenu || panel.playerMenu)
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

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: panel
            required property var modelData

            property bool expanded: false
            property bool wifiMenu: false
            property bool bluetoothMenu: false
            property bool audioMenu: false
            property int audioTab: 0
            property bool playerMenu: false

            Component.onCompleted: root.registerPanel(modelData.name, panel)
            Component.onDestruction: root.unregisterPanel(modelData.name)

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
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                width: panel.expanded ? 600 : 0
                height: !panel.expanded ? 0 : ((panel.wifiMenu || panel.bluetoothMenu || panel.audioMenu) ? 640 : (panel.playerMenu ? 620 : 520))
                visible: true
                opacity: panel.expanded ? 1 : 0

                Behavior on width { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
                Behavior on height { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }

                SiluetaIsla {
                    anchors.fill: parent
                    wing: 16
                    cornerRadius: panel.expanded ? 24 : 12
                    fill: root.base
                    Behavior on cornerRadius { NumberAnimation { duration: 180 } }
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

                    RowLayout {
                        anchors.centerIn: parent
                        visible: !panel.expanded
                        spacing: 9

                        Text {
                            text: "●"
                            color: "#8bd5ca"
                            font.pixelSize: 12
                        }
                        Text {
                            text: root.clockText
                            color: "#e5e9f0"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 26
                        visible: panel.expanded && !panel.wifiMenu && !panel.bluetoothMenu && !panel.audioMenu
                        spacing: 12

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 96
                            radius: 14
                            color: root.surface

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 14
                                spacing: 12
                                Rectangle {
                                    Layout.preferredWidth: 68
                                    Layout.preferredHeight: 68
                                    radius: 10
                                    color: root.surfaceHover
                                    clip: true
                                    Image {
                                        anchors.fill: parent
                                        source: root.mediaArtUrl
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        visible: status === Image.Ready
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        visible: root.mediaArtUrl === ""
                                        text: "󰎆"
                                        color: root.accent
                                        font.pixelSize: 27
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Text { text: root.mediaTitle; color: root.foreground; font.pixelSize: 15; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                                    Text {
                                        text: root.mediaArtist + " · " + (root.activePlayer ? root.activePlayer.identity : "Media") + " ▾"
                                        color: root.mutedForeground
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                        MouseArea { anchors.fill: parent; onClicked: panel.playerMenu = !panel.playerMenu }
                                    }
                                    RowLayout {
                                        Layout.alignment: Qt.AlignRight
                                        spacing: 16
                                        Text { text: "󰒮"; color: root.accent; font.pixelSize: 18; MouseArea { anchors.fill: parent; onClicked: root.activePlayer?.previous() } }
                                        Text { text: root.mediaStatus === "Playing" ? "󰏤" : "󰐊"; color: root.foreground; font.pixelSize: 20; MouseArea { anchors.fill: parent; onClicked: root.activePlayer?.togglePlaying() } }
                                        Text { text: "󰒭"; color: root.accent; font.pixelSize: 18; MouseArea { anchors.fill: parent; onClicked: root.activePlayer?.next() } }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: panel.playerMenu ? Math.min(120, root.players.length * 42 + 8) : 0
                            visible: panel.playerMenu
                            radius: 12
                            color: root.surface
                            clip: true
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 6
                                spacing: 4
                                Repeater {
                                    model: root.players
                                    delegate: Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 36
                                        radius: 9
                                        color: modelData.uniqueId === root.selectedPlayerId ? "#40f1f1f1" : "transparent"
                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 8
                                            Text { text: modelData.playbackState === MprisPlaybackState.Playing ? "󰐊" : "󰏤"; color: root.accent; font.pixelSize: 14 }
                                            Text { text: modelData.identity; color: root.foreground; font.pixelSize: 11; Layout.fillWidth: true; elide: Text.ElideRight }
                                            Text { text: modelData.trackTitle || "No media"; color: root.mutedForeground; font.pixelSize: 10; Layout.preferredWidth: 190; elide: Text.ElideRight }
                                        }
                                        MouseArea { anchors.fill: parent; onClicked: { root.selectedPlayerId = modelData.uniqueId; panel.playerMenu = false; root.updateMedia() } }
                                    }
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 62
                                radius: 14
                                color: root.wifiEnabled ? root.accent : root.surface
                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    Text { text: "󰖩"; color: root.wifiEnabled ? root.accentForeground : root.accent; font.pixelSize: 20 }
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Text { text: "Wi‑Fi"; color: root.wifiEnabled ? root.accentForeground : root.foreground; font.pixelSize: 12; font.weight: Font.DemiBold }
                                        Text { text: root.wifiName; color: root.wifiEnabled ? root.accentForeground : root.mutedForeground; font.pixelSize: 10; elide: Text.ElideRight; Layout.fillWidth: true }
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        panel.wifiMenu = true
                                        root.wifiMessage = ""
                                        wifiRescanProcess.running = true
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 62
                                radius: 14
                                color: root.bluetoothEnabled ? root.accent : root.surface
                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    Text { text: "󰂯"; color: root.bluetoothEnabled ? root.accentForeground : root.accent; font.pixelSize: 20 }
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Text { text: "Bluetooth"; color: root.bluetoothEnabled ? root.accentForeground : root.foreground; font.pixelSize: 12; font.weight: Font.DemiBold }
                                        Text { text: root.bluetoothEnabled ? "On" : "Off"; color: root.bluetoothEnabled ? root.accentForeground : root.mutedForeground; font.pixelSize: 10 }
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        panel.bluetoothMenu = true
                                        root.bluetoothMessage = ""
                                        if (root.bluetoothEnabled)
                                            bluetoothScanProcess.running = true
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 46
                            radius: 23
                            color: root.surface
                            clip: true
                            Rectangle { width: parent.width * (root.muted ? 0 : root.volume); height: parent.height; radius: parent.radius; color: root.accent }
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 16
                                anchors.rightMargin: 16
                                Text { text: root.muted ? "󰝟" : "󰕾"; color: root.accentForeground; font.pixelSize: 18 }
                                Item { Layout.fillWidth: true }
                                Text { text: !root.volumeReady ? "Volume  …" : (root.muted ? "Muted" : "Volume  " + Math.round(root.volume * 100) + "%"); color: root.foreground; font.pixelSize: 12; font.weight: Font.DemiBold }
                            }
                            MouseArea {
                                anchors.fill: parent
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
                            Layout.fillWidth: true
                            Layout.preferredHeight: 46
                            radius: 23
                            color: root.surface
                            clip: true
                            Rectangle { width: parent.width * root.brightness; height: parent.height; radius: parent.radius; color: root.accent }
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 16
                                anchors.rightMargin: 16
                                Text { text: "󰃠"; color: root.accentForeground; font.pixelSize: 18 }
                                Item { Layout.fillWidth: true }
                                Text { text: "Brightness  " + Math.round(root.brightness * 100) + "%"; color: root.foreground; font.pixelSize: 12; font.weight: Font.DemiBold }
                            }
                            MouseArea {
                                anchors.fill: parent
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
                            Layout.fillWidth: true
                            Layout.preferredHeight: 46
                            radius: 12
                            color: root.surface
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                Text { text: "󰓃"; color: root.accent; font.pixelSize: 17 }
                                Text { text: "Audio devices"; color: root.foreground; font.pixelSize: 11; Layout.fillWidth: true }
                                Text { text: "󰅂"; color: root.mutedForeground; font.pixelSize: 14 }
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    panel.audioMenu = true
                                    audioSinksProcess.running = true
                                    audioSourcesProcess.running = true
                                    audioAppsProcess.running = true
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 64
                            radius: 12
                            color: root.surface
                            clip: true
                            Row {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 3
                                Repeater {
                                    model: 28
                                    delegate: Rectangle {
                                        required property int index
                                        width: Math.max(2, (parent.width - (27 * parent.spacing)) / 28)
                                        height: Math.max(2, Math.min(parent.height, parent.height * ((root.spectrum.length > index ? root.spectrum[index] : 0) / 100)))
                                        anchors.bottom: parent.bottom
                                        radius: 2
                                        color: root.mediaStatus === "Playing" ? root.accent : root.mutedForeground
                                        opacity: root.mediaStatus === "Playing" ? 0.9 : 0.35
                                        Behavior on height { NumberAnimation { duration: 18 } }
                                    }
                                }
                            }
                            MouseArea { anchors.fill: parent; onClicked: root.activePlayer?.togglePlaying() }
                        }
                        Text {
                            text: "Super + ` · Escape"
                            color: root.mutedForeground
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 11
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 26
                        visible: panel.expanded && panel.wifiMenu
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "󰁍  Wi‑Fi networks"
                                color: root.foreground
                                font.pixelSize: 20
                                font.weight: Font.DemiBold
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: "󰑐"
                                color: root.accent
                                font.pixelSize: 18
                                MouseArea { anchors.fill: parent; onClicked: wifiRescanProcess.running = true }
                            }
                            Text {
                                text: "󰅖"
                                color: root.mutedForeground
                                font.pixelSize: 18
                                MouseArea { anchors.fill: parent; onClicked: panel.wifiMenu = false }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 48
                            radius: 12
                            color: root.wifiEnabled ? root.accent : root.surface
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
                                    onAccepted: wifiConnectProcess.running = true
                                }
                                Text { text: "Connect"; color: root.accent; font.pixelSize: 11; MouseArea { anchors.fill: parent; onClicked: wifiConnectProcess.running = true } }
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
                                                text: modelData.connected ? "Disconnect" : "Connect"
                                                color: root.accent
                                                font.pixelSize: 10
                                                MouseArea {
                                                    anchors.fill: parent
                                                    onClicked: {
                                                        if (modelData.connected) {
                                                            root.run("$HOME/.local/bin/notch-wifi-helper disconnect")
                                                        } else if (modelData.saved || modelData.security === "Open") {
                                                            root.wifiConnectSsid = modelData.ssid
                                                            root.wifiConnectPassword = ""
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
                        visible: panel.expanded && panel.audioMenu
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: "󰓃  Audio devices"; color: root.foreground; font.pixelSize: 20; font.weight: Font.DemiBold }
                            Item { Layout.fillWidth: true }
                            Text { text: "󰑐"; color: root.accent; font.pixelSize: 18; MouseArea { anchors.fill: parent; onClicked: { audioSinksProcess.running = true; audioSourcesProcess.running = true; audioAppsProcess.running = true } } }
                            Text { text: "󰅖"; color: root.mutedForeground; font.pixelSize: 18; MouseArea { anchors.fill: parent; onClicked: panel.audioMenu = false } }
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
                                text: "󰑐"
                                color: root.accent
                                font.pixelSize: 18
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        if (root.bluetoothEnabled)
                                            bluetoothScanProcess.running = true
                                    }
                                }
                            }
                            Text {
                                text: "󰅖"
                                color: root.mutedForeground
                                font.pixelSize: 18
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        panel.bluetoothMenu = false
                                        bluetoothStopScanProcess.running = true
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 48
                            radius: 12
                            color: root.bluetoothEnabled ? root.accent : root.surface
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
                                                text: modelData.connected ? "Disconnect" : (modelData.paired ? "Connect" : "Blueman")
                                                color: root.accent
                                                font.pixelSize: 10
                                                MouseArea {
                                                    anchors.fill: parent
                                                    onClicked: {
                                                        if (!modelData.paired) {
                                                            root.run("blueman-manager")
                                                            return
                                                        }
                                                        root.bluetoothAction = modelData.connected ? "disconnect" : "connect"
                                                        root.bluetoothAddress = modelData.address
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
