import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    property bool open: false
    property bool wallpaperAccentReady: false
    property color wallpaperAccent: "#8BD5CA"
    property color wallpaperAccentAlt: "#3F827B"
    property color wallpaperAccentForeground: "#07120F"
    readonly property color accent: wallpaperAccentReady ? wallpaperAccent : "#8BD5CA"
    readonly property color accentAlt: wallpaperAccentReady ? wallpaperAccentAlt : "#3F827B"
    readonly property color accentForeground: wallpaperAccentReady ? wallpaperAccentForeground : "#07120F"

    function runAction(command) {
        actionProcess.command = ["sh", "-c", command];
        actionProcess.running = true;
        root.open = false;
    }

    function refreshWallpaperAccent() {
        if (!wallpaperThemeProcess.running)
            wallpaperThemeProcess.running = true;

    }

    onOpenChanged: {
        if (open)
            refreshWallpaperAccent();

    }
    Component.onCompleted: refreshWallpaperAccent()

    Process {
        id: actionProcess
    }

    Process {
        id: wallpaperThemeProcess

        command: [Quickshell.env("HOME") + "/.local/bin/desktop-wallpaper-backend", "theme"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const theme = JSON.parse(text).theme;
                    if (!theme || !/^#[0-9a-fA-F]{6}$/.test(theme.accent) || !/^#[0-9a-fA-F]{6}$/.test(theme.accentMuted))
                        return ;

                    root.wallpaperAccent = theme.accent;
                    root.wallpaperAccentAlt = theme.accentMuted;
                    root.wallpaperAccentForeground = /^#[0-9a-fA-F]{6}$/.test(theme.accentForeground) ? theme.accentForeground : "#07120F";
                    root.wallpaperAccentReady = true;
                } catch (error) {
                    root.wallpaperAccentReady = false;
                }
            }
        }

    }

    IpcHandler {
        function toggle() : string {
            root.open = !root.open;
            return root.open ? "open" : "closed";
        }

        function show() : string {
            root.open = true;
            return "open";
        }

        function hide() : string {
            root.open = false;
            return "closed";
        }

        target: "logout-panel"
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: panel

            required property var modelData

            screen: modelData
            implicitWidth: screen.width
            implicitHeight: screen.height
            color: "transparent"
            aboveWindows: true
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "logout-panel"
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            Item {
                id: dismissArea

                anchors.fill: parent
                visible: root.open

                FocusScope {
                    anchors.fill: parent
                    focus: root.open
                    Keys.onEscapePressed: root.open = false
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.open = false
                }

            }

            Rectangle {
                id: controls

                width: 332
                height: 94
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.open ? parent.height - height - 70 : parent.height + 20
                radius: height / 2
                color: "#f20a0a0a"
                border.color: "#2affffff"
                border.width: 1
                opacity: root.open ? 1 : 0

                Row {
                    anchors.centerIn: parent
                    spacing: 14

                    LogoutAction {
                        icon: "󰍃"
                        command: "hyprctl dispatch 'hl.dsp.exit()'"
                    }

                    LogoutAction {
                        icon: "󰤄"
                        command: "systemctl suspend"
                    }

                    LogoutAction {
                        icon: "󰜉"
                        command: "systemctl reboot"
                    }

                    LogoutAction {
                        icon: "󰐥"
                        command: "systemctl poweroff"
                    }

                }

                Behavior on y {
                    NumberAnimation {
                        duration: 340
                        easing.type: Easing.OutCubic
                    }

                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: 340
                        easing.type: Easing.OutCubic
                    }

                }

            }

            mask: Region {
                item: controls

                Region {
                    item: root.open ? dismissArea : null
                    intersection: Intersection.Combine
                }

            }

        }

    }

    component LogoutAction: Rectangle {
        id: action

        property string icon: ""
        property string command: ""

        width: 62
        height: 62
        radius: width / 2
        color: hover.containsMouse ? root.accent : "#1cffffff"
        border.color: hover.containsMouse ? root.accent : "#2affffff"
        border.width: 1
        scale: hover.pressed ? 0.9 : (hover.containsMouse ? 1.06 : 1)

        Text {
            anchors.centerIn: parent
            text: action.icon
            color: hover.containsMouse ? root.accentForeground : root.accent
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 25

            Behavior on color {
                ColorAnimation {
                    duration: 150
                }

            }

        }

        MouseArea {
            id: hover

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.runAction(action.command)
        }

        Behavior on color {
            ColorAnimation {
                duration: 150
            }

        }

        Behavior on border.color {
            ColorAnimation {
                duration: 150
            }

        }

        Behavior on scale {
            NumberAnimation {
                duration: 150
                easing.type: Easing.OutCubic
            }

        }

    }

}
