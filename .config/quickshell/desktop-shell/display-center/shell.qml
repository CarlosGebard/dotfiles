import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    property var panels: ({
    })
    readonly property string backend: Quickshell.env("HOME") + "/.local/bin/screen-manager.sh"

    function panelFor(name) {
        if (name && name !== "all" && panels[name])
            return panels[name];

        const names = Object.keys(panels);
        return names.length ? panels[names[0]] : null;
    }

    function registerPanel(name, panel) {
        const next = Object.assign({
        }, panels);
        next[name] = panel;
        panels = next;
    }

    function unregisterPanel(name) {
        const next = Object.assign({
        }, panels);
        delete next[name];
        panels = next;
    }

    IpcHandler {
        function toggle(screenName: string) : string {
            const panel = root.panelFor(screenName);
            if (!panel)
                return "unavailable";

            panel.open = !panel.open;
            if (panel.open)
                panel.refresh();

            return panel.open ? "open" : "closed";
        }

        function open(screenName: string) : string {
            const panel = root.panelFor(screenName);
            if (!panel)
                return "unavailable";

            panel.open = true;
            panel.refresh();
            return "open";
        }

        function close(screenName: string) : string {
            const panel = root.panelFor(screenName);
            if (!panel)
                return "unavailable";

            panel.open = false;
            return "closed";
        }

        target: "display-center"
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: panel

            required property var modelData
            property bool open: false
            property bool loading: false
            property bool applying: false
            property string message: "Leyendo pantallas conectadas…"
            property string selectedOutput: ""
            property string activeProfile: "custom"
            property var monitors: []

            function profileLabel(profile) {
                if (profile === "laptop")
                    return "Solo laptop";

                if (profile === "external")
                    return "Solo externa";

                if (profile === "extend")
                    return "Extendido";

                if (profile === "mirror")
                    return "Duplicado";

                return "Personalizado";
            }

            function externalMonitors() {
                return monitors.filter((monitor) => {
                    return monitor.kind === "external";
                });
            }

            function refresh() {
                if (loading || applying)
                    return ;

                loading = true;
                message = "Leyendo pantallas conectadas…";
                statusProcess.running = true;
            }

            function applyProfile(profile) {
                if (applying)
                    return ;

                if (profile !== "laptop" && !selectedOutput) {
                    message = "Conecta una pantalla externa para usar este perfil.";
                    return ;
                }
                applying = true;
                message = profile === "laptop" ? "Activando la pantalla interna…" : "Aplicando el perfil en " + selectedOutput + "…";
                applyProcess.command = [root.backend, "apply", profile, selectedOutput];
                applyProcess.running = true;
            }

            Component.onCompleted: root.registerPanel(modelData.name, panel)
            Component.onDestruction: root.unregisterPanel(modelData.name)
            onOpenChanged: {
                if (open)
                    refresh();

            }
            screen: modelData
            implicitWidth: screen.width
            implicitHeight: screen.height
            color: "transparent"
            aboveWindows: true
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "display-center"
            WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            FocusScope {
                anchors.fill: parent
                focus: panel.open
                Keys.onEscapePressed: panel.open = false
            }

            Process {
                id: statusProcess

                command: [root.backend, "status"]

                stdout: StdioCollector {
                    onStreamFinished: {
                        panel.loading = false;
                        try {
                            const result = JSON.parse(text.trim());
                            if (result.status !== "ok")
                                throw new Error();

                            panel.monitors = result.monitors || [];
                            panel.activeProfile = result.activeProfile || "custom";
                            const choices = panel.externalMonitors();
                            if (!choices.some((monitor) => {
                                return monitor.name === panel.selectedOutput;
                            }))
                                panel.selectedOutput = choices.length ? choices[0].name : "";

                            panel.message = choices.length ? "Perfil actual: " + profileLabel(panel.activeProfile) + ". Elige cómo usar " + panel.selectedOutput + "." : "No hay una pantalla externa conectada.";
                        } catch (error) {
                            panel.monitors = [];
                            panel.selectedOutput = "";
                            panel.message = "No se pudo consultar Hyprland.";
                        }
                    }
                }

            }

            Process {
                id: applyProcess

                stdout: StdioCollector {
                    onStreamFinished: {
                        panel.applying = false;
                        try {
                            const result = JSON.parse(text.trim());
                            panel.message = result.status === "ok" ? "Perfil aplicado. Actualizando estado…" : (result.message || "No se pudo aplicar el perfil.");
                        } catch (error) {
                            panel.message = "No se pudo aplicar el perfil.";
                        }
                        panel.refresh();
                    }
                }

            }

            Rectangle {
                anchors.fill: parent
                color: "#73000000"
                visible: panel.open
                opacity: panel.open ? 1 : 0

                MouseArea {
                    anchors.fill: parent
                    onClicked: panel.open = false
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: 180
                    }

                }

            }

            Rectangle {
                id: surface

                width: 720
                height: Math.min(parent.height - 56, content.implicitHeight + 40)
                anchors.centerIn: parent
                visible: panel.open
                opacity: panel.open ? 1 : 0
                scale: panel.open ? 1 : 0.97
                radius: 28
                color: "#f0101010"
                border.width: 1
                border.color: "#34ffffff"

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                    }
                }

                ColumnLayout {
                    id: content

                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 16

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: "DISPLAY CENTER"
                            color: "#f4f4f4"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 18
                            font.letterSpacing: 1.8
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            width: 34
                            height: 34
                            radius: 17
                            color: closeHover.hovered ? "#24ffffff" : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: "×"
                                color: "#d9d9d9"
                                font.pixelSize: 25
                            }

                            HoverHandler {
                                id: closeHover
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: panel.open = false
                            }

                        }

                    }

                    Text {
                        Layout.fillWidth: true
                        text: panel.message
                        color: "#a8a8a8"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 124
                        radius: 18
                        color: "#171717"
                        border.color: "#25ffffff"
                        border.width: 1

                        Row {
                            anchors.centerIn: parent
                            spacing: 14

                            Repeater {
                                model: panel.monitors

                                delegate: Rectangle {
                                    required property var modelData

                                    width: Math.max(118, Math.min(200, modelData.width / Math.max(1, modelData.height) * 78 + 40))
                                    height: 86
                                    radius: 12
                                    color: modelData.active ? (modelData.focused ? "#2a5a87" : "#232323") : "#171717"
                                    border.color: modelData.active ? "#75c8ff" : "#3f3f3f"
                                    border.width: 1
                                    opacity: modelData.active ? 1 : 0.58

                                    Column {
                                        anchors.centerIn: parent
                                        spacing: 5

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: modelData.kind === "internal" ? "󰌢" : (modelData.kind === "virtual" ? "󰘸" : "󰍹")
                                            color: "#d9efff"
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 25
                                        }

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: modelData.name
                                            color: "#f4f4f4"
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 11
                                        }

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: modelData.active ? "ACTIVA" : "EN ESPERA"
                                            color: modelData.active ? "#9dd7ff" : "#8d8d8d"
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 9
                                            font.letterSpacing: 1
                                        }

                                    }

                                }

                            }

                        }

                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        visible: panel.externalMonitors().length > 0
                        spacing: 7

                        Text {
                            text: "PANTALLA EXTERNA"
                            color: "#8f8f8f"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 10
                            font.letterSpacing: 1.4
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Repeater {
                                model: panel.externalMonitors()

                                delegate: Rectangle {
                                    required property var modelData

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 54
                                    radius: 13
                                    color: panel.selectedOutput === modelData.name ? "#1f4d70" : "#1b1b1b"
                                    border.color: panel.selectedOutput === modelData.name ? "#75c8ff" : "#2b2b2b"
                                    border.width: 1

                                    Column {
                                        anchors.centerIn: parent

                                        Text {
                                            text: modelData.description || modelData.name
                                            color: "#f2f2f2"
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 11
                                            elide: Text.ElideRight
                                            width: parent.width - 20
                                            horizontalAlignment: Text.AlignHCenter
                                        }

                                        Text {
                                            text: modelData.width + "×" + modelData.height + " · " + Math.round(modelData.refreshRate) + " Hz"
                                            color: "#a4a4a4"
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 10
                                            anchors.horizontalCenter: parent.horizontalCenter
                                        }

                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: panel.selectedOutput = modelData.name
                                    }

                                }

                            }

                        }

                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 10
                        rowSpacing: 10

                        DisplayAction {
                            profile: "laptop"
                            title: "Solo laptop"
                            detail: "Enciende la interna y mueve los workspaces aquí."
                            icon: "󰌢"
                            actionEnabled: true
                            onClicked: panel.applyProfile("laptop")
                        }

                        DisplayAction {
                            profile: "external"
                            title: "Solo externa"
                            detail: "Usa " + (panel.selectedOutput || "la pantalla elegida") + " como escritorio."
                            icon: "󰍹"
                            actionEnabled: !!panel.selectedOutput
                            onClicked: panel.applyProfile("external")
                        }

                        DisplayAction {
                            profile: "extend"
                            title: "Extender"
                            detail: "Mantiene laptop y externa como escritorios separados."
                            icon: "󰍺"
                            actionEnabled: !!panel.selectedOutput
                            onClicked: panel.applyProfile("extend")
                        }

                        DisplayAction {
                            profile: "mirror"
                            title: "Duplicar"
                            detail: "Refleja la laptop en " + (panel.selectedOutput || "la pantalla elegida") + "."
                            icon: "󰍹"
                            actionEnabled: !!panel.selectedOutput
                            onClicked: panel.applyProfile("mirror")
                        }

                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: "Las salidas virtuales se administran desde sus atajos de tablet."
                            color: "#777777"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 10
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        Text {
                            text: panel.loading ? "ACTUALIZANDO" : (panel.applying ? "APLICANDO" : "")
                            color: "#78c9ff"
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 10
                            font.letterSpacing: 1
                        }

                    }

                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }

                }

                Behavior on scale {
                    NumberAnimation {
                        duration: 220
                        easing.type: Easing.OutCubic
                    }

                }

            }

            mask: Region {
                item: open ? surface : null
            }

            component DisplayAction: Rectangle {
                property string title: ""
                property string detail: ""
                property string icon: ""
                property string profile: ""
                property bool actionEnabled: true
                readonly property bool active: panel.activeProfile === profile

                signal clicked()

                Layout.fillWidth: true
                Layout.preferredHeight: 78
                radius: 16
                color: active ? "#1f4d70" : (actionHover.hovered && actionEnabled ? "#242424" : "#191919")
                border.color: active || (actionHover.hovered && actionEnabled) ? "#75c8ff" : "#2d2d2d"
                border.width: active ? 2 : 1
                opacity: actionEnabled ? 1 : 0.45

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: icon
                    color: "#a8dcff"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 24
                }

                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 52
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Text {
                        text: title
                        color: "#f4f4f4"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                    }

                    Text {
                        text: detail
                        color: "#9a9a9a"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 10
                        width: parent.width
                        wrapMode: Text.WordWrap
                    }

                }

                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.top: parent.top
                    anchors.topMargin: 10
                    visible: active
                    text: "ACTIVO"
                    color: "#d6efff"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 9
                    font.letterSpacing: 1
                }

                HoverHandler {
                    id: actionHover
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: parent.actionEnabled
                    onClicked: parent.clicked()
                }

            }

        }

    }

}
