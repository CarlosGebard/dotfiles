import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    property var panels: ({})
    readonly property string backend: Quickshell.env("HOME") + "/.local/bin/desktop-wallpaper-backend"

    function panelFor(name) {
        if (name && name !== "all" && panels[name])
            return panels[name]
        const names = Object.keys(panels)
        return names.length ? panels[names[0]] : null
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

    IpcHandler {
        target: "wallpaper-manager"

        function toggle(screenName: string): string {
            const panel = root.panelFor(screenName)
            if (!panel)
                return "unavailable"
            panel.open = !panel.open
            if (panel.open)
                panel.refresh()
            return panel.open ? "open" : "closed"
        }

        function show(screenName: string): string {
            const panel = root.panelFor(screenName)
            if (!panel)
                return "unavailable"
            panel.open = true
            panel.refresh()
            return "open"
        }

        function hide(screenName: string): string {
            const panel = root.panelFor(screenName)
            if (!panel)
                return "unavailable"
            panel.open = false
            return "closed"
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: panel
            required property var modelData
            property bool open: false
            property bool loading: false
            property bool applying: false
            property string message: "Cargando wallpapers…"
            property var wallpapers: []
            property int selectedIndex: 0
            property color previewAccent: "#8BD5CA"
            property string requestedPreviewPath: ""
            property string activePreviewPath: ""

            Component.onCompleted: root.registerPanel(modelData.name, panel)
            Component.onDestruction: root.unregisterPanel(modelData.name)

            function refresh() {
                if (loading)
                    return
                loading = true
                message = "Leyendo Wallpapers-PC…"
                listProcess.running = true
            }

            function select(index) {
                if (index < 0 || index >= wallpapers.length)
                    return
                selectedIndex = index
                carousel.currentIndex = index
                previewSelected()
            }

            function previewSelected() {
                if (!wallpapers.length)
                    return
                requestedPreviewPath = wallpapers[selectedIndex].path
                if (!previewProcess.running) {
                    activePreviewPath = requestedPreviewPath
                    previewProcess.running = true
                }
            }

            function move(delta) {
                if (!wallpapers.length)
                    return
                select((selectedIndex + delta + wallpapers.length) % wallpapers.length)
            }

            function applySelected() {
                if (!wallpapers.length || applying)
                    return
                applying = true
                message = "Aplicando “" + wallpapers[selectedIndex].name + "”…"
                applyProcess.command = [root.backend, "apply", wallpapers[selectedIndex].path]
                applyProcess.running = true
            }

            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "transparent"
            aboveWindows: true
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "desktop-wallpaper-manager"
            WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            visible: open

            Process {
                id: listProcess
                command: [root.backend, "list"]
                stdout: StdioCollector {
                    onStreamFinished: {
                        try {
                            const result = JSON.parse(text)
                            panel.wallpapers = result.wallpapers || []
                            panel.selectedIndex = Math.min(panel.selectedIndex, Math.max(0, panel.wallpapers.length - 1))
                            panel.message = panel.wallpapers.length ? panel.wallpapers.length + " wallpapers" : "No hay imágenes compatibles en Wallpapers-PC."
                            panel.previewSelected()
                        } catch (error) {
                            panel.wallpapers = []
                            panel.message = "No se pudo leer la biblioteca de wallpapers."
                        }
                        panel.loading = false
                    }
                }
                onExited: code => {
                    if (code !== 0 && panel.loading) {
                        panel.loading = false
                        panel.message = "No se pudo abrir Wallpapers-PC."
                    }
                }
            }

            Process {
                id: applyProcess
                stdout: StdioCollector {
                    onStreamFinished: {
                        try {
                            const result = JSON.parse(text)
                            panel.message = result.ok ? "Wallpaper aplicado en " + result.monitors.join(", ") : (result.error || "No se pudo aplicar.")
                        } catch (error) {
                            panel.message = "No se pudo aplicar el wallpaper."
                        }
                    }
                }
                onExited: code => {
                    panel.applying = false
                    if (code === 0)
                        panel.open = false
                }
            }

            Process {
                id: previewProcess
                command: [root.backend, "preview", panel.activePreviewPath]
                stdout: StdioCollector {
                    onStreamFinished: {
                        try {
                            const result = JSON.parse(text)
                            if (result.ok && result.theme && /^#[0-9a-fA-F]{6}$/.test(result.theme.accent)
                                    && panel.activePreviewPath === panel.requestedPreviewPath)
                                panel.previewAccent = result.theme.accent
                        } catch (error) {}
                    }
                }
                onExited: {
                    if (panel.requestedPreviewPath !== panel.activePreviewPath) {
                        panel.activePreviewPath = panel.requestedPreviewPath
                        previewProcess.running = true
                    }
                }
            }

            FocusScope {
                anchors.fill: parent
                focus: panel.open
                Keys.onEscapePressed: panel.open = false
                Keys.onLeftPressed: panel.move(-1)
                Keys.onRightPressed: panel.move(1)
                Keys.onReturnPressed: panel.applySelected()
                Keys.onEnterPressed: panel.applySelected()
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_R) {
                        panel.refresh()
                        event.accepted = true
                    }
                }
            }

            Rectangle {
                id: dialog
                width: Math.min(parent.width - 48, 1060)
                height: Math.min(parent.height - 48, 680)
                anchors.centerIn: parent
                radius: 28
                color: "#f0151515"
                border.color: "#33ffffff"
                border.width: 1

                MouseArea {
                    anchors.fill: parent
                    onClicked: mouse => mouse.accepted = true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 28
                    spacing: 16

                    RowLayout {
                        Layout.fillWidth: true

                        ColumnLayout {
                            spacing: 3
                            Text {
                                text: "WALLPAPERS"
                                color: "#f6f6f6"
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 22
                                font.letterSpacing: 2.2
                            }
                            Text {
                                text: "Wallpapers-PC · Carrusel local"
                                color: "#9c9c9c"
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            width: 14
                            height: 14
                            radius: 7
                            color: panel.previewAccent
                            border.width: 1
                            border.color: "#66ffffff"
                            Behavior on color { ColorAnimation { duration: 180 } }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: panel.message
                        color: panel.applying ? "#f0ca7a" : "#b6b6b6"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 360

                        ListView {
                            id: carousel
                            anchors.fill: parent
                            orientation: ListView.Horizontal
                            model: panel.wallpapers
                            spacing: 18
                            clip: true
                            snapMode: ListView.SnapOneItem
                            highlightRangeMode: ListView.StrictlyEnforceRange
                            highlightMoveDuration: 110
                            flickDeceleration: 8200
                            maximumFlickVelocity: 5200
                            cacheBuffer: 1400
                            preferredHighlightBegin: Math.max(0, (width - 570) / 2)
                            preferredHighlightEnd: Math.max(0, (width + 570) / 2)
                            currentIndex: panel.selectedIndex
                            onCurrentIndexChanged: panel.select(currentIndex)
                            boundsBehavior: Flickable.StopAtBounds

                            delegate: Item {
                                required property var modelData
                                required property int index
                                width: 552
                                height: carousel.height
                                readonly property real distance: Math.abs(index - carousel.currentIndex)

                                scale: distance === 0 ? 1 : 0.86
                                opacity: distance === 0 ? 1 : 0.48
                                Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
                                Behavior on opacity { NumberAnimation { duration: 90 } }

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 530
                                    height: Math.min(parent.height - 20, 392)
                                    radius: 20
                                    color: "#242424"
                                    border.width: index === carousel.currentIndex ? 2 : 1
                                    border.color: index === carousel.currentIndex ? "#d9e7ff" : "#36ffffff"
                                    clip: true

                                    Image {
                                        anchors.fill: parent
                                        source: modelData.url
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                    }

                                    Rectangle {
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.bottom: parent.bottom
                                        height: 62
                                        color: "#bb080808"

                                        Text {
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.margins: 18
                                            text: modelData.name
                                            color: "#f5f5f5"
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 13
                                            elide: Text.ElideRight
                                        }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        if (index === panel.selectedIndex)
                                            panel.applySelected()
                                        else
                                            panel.select(index)
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !panel.loading && !panel.wallpapers.length
                            text: "No se encontraron wallpapers"
                            color: "#9d9d9d"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 16
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignHCenter
                        Text {
                            text: panel.wallpapers.length ? (panel.selectedIndex + 1) + " / " + panel.wallpapers.length : ""
                            color: "#9d9d9d"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }
    }
}
