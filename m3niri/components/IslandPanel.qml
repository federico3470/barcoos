import QtQuick
import QtQuick.Layouts
import Quickshell
import "../services"

// Panel expandido de la isla: una tarjeta por gesto de rueda.
Item {
    id: root

    property string screenName: ""

    implicitWidth: 440
    implicitHeight: card.height

    readonly property var output: Niri.outputFor(root.screenName)
    readonly property var mode: Niri.currentMode(root.output)
    readonly property var modes: Niri.uniqueModes(root.output).slice(0, 6)
    readonly property var rates: {
        if (!root.output || !root.mode || !Array.isArray(root.output.modes))
            return [];
        const seen = {};
        const list = [];
        const modes = root.output.modes;
        for (let i = 0; i < modes.length; i++) {
            const m = modes[i];
            if (m.width !== root.mode.width || m.height !== root.mode.height)
                continue;
            const hz = Niri.modeHz(m);
            if (hz > 0 && !seen[hz]) {
                seen[hz] = true;
                list.push(hz);
            }
        }
        list.sort(function (a, b) { return b - a; });
        return list.slice(0, 5);
    }
    readonly property var scales: [100, 125, 150, 175, 200]
    readonly property int currentHz: Niri.modeHz(root.mode)
    // niri expone la escala dentro de "logical", no en la raíz del output.
    readonly property real currentScale: {
        if (!root.output || !root.output.logical)
            return 1.0;
        const s = root.output.logical.scale;
        return (s && s > 0) ? s : 1.0;
    }
    readonly property var pageNames: ["Ahora", "Pantalla", "Sistema"]
    readonly property string updateLabel: Sys.updatesPending > 0
        ? "Actualizar (" + Sys.updatesPending + ")"
        : "Actualizar"
    readonly property string checkLabel: Sys.checkingUpdates
        ? "Buscando…"
        : Sys.updatesPending === 0
            ? "Todo al día"
            : Sys.updatesPending > 0
                ? "Buscar de nuevo"
                : "Buscar actualizaciones"

    property string pendingPower: ""

    function goTo(page) {
        ShellState.islandPage = Math.max(0, Math.min(2, page));
    }

    function askPower(action) {
        if (root.pendingPower === action) {
            root.pendingPower = "";
            powerConfirm.stop();
            ShellState.closeIsland();
            if (action === "reboot")
                Sys.reboot();
            else
                Sys.poweroff();
            return;
        }
        root.pendingPower = action;
        powerConfirm.restart();
    }

    Timer {
        id: powerConfirm
        interval: 3200
        onTriggered: root.pendingPower = ""
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
        id: card
        width: parent.width
        height: 404
        radius: 30
        color: "transparent"
        border.width: 1
        border.color: Theme.glassBorder
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.glassTop }
            GradientStop { position: 0.45; color: Theme.glass }
            GradientStop { position: 1.0; color: Theme.glassBottom }
        }

        property real rise: 12
        transform: Translate { y: card.rise }
        opacity: 0

        NumberAnimation on rise {
            from: 12
            to: 0
            duration: 300
            easing.type: Easing.OutCubic
        }

        NumberAnimation on opacity {
            from: 0
            to: 1
            duration: 200
            easing.type: Easing.OutCubic
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.05) }
                GradientStop { position: 0.4; color: "transparent" }
            }
        }

        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: 1
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            height: 1
            radius: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.5; color: Theme.glassSheen }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 8

            // ------------------------------------------------------- cabecera
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 30
                spacing: 8

                Text {
                    text: root.pageNames[ShellState.islandPage]
                    color: Theme.onSurface
                    font.family: Theme.fontFamily
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }

                Text {
                    text: "·  " + (root.output ? (root.output.name || "") : "")
                    visible: root.output !== null
                    color: Theme.onSurfaceVariant
                    font.family: Theme.fontFamily
                    font.pixelSize: 10.5
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 28
                    height: 28
                    radius: 14
                    color: closeMouse.containsMouse
                        ? Theme.surfaceContainerHigh : "transparent"

                    Behavior on color {
                        ColorAnimation { duration: 140 }
                    }

                    M3Icon {
                        anchors.centerIn: parent
                        glyph: "close"
                        size: 15
                        color: Theme.onSurfaceVariant
                    }

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ShellState.closeIsland()
                    }
                }
            }

            // ---------------------------------------------------------- deck
            Item {
                id: deck
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                Row {
                    id: pages
                    width: deck.width * 3
                    height: deck.height
                    x: -ShellState.islandPage * deck.width

                    Behavior on x {
                        NumberAnimation { duration: 330; easing.type: Easing.OutCubic }
                    }

                    // ------------------------------------------- página 0: ahora
                    Item {
                        width: deck.width
                        height: deck.height

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 2
                            spacing: 2

                            Text {
                                text: Qt.formatTime(clock.date, "HH:mm")
                                color: Theme.onSurface
                                font.family: Theme.fontFamily
                                font.pixelSize: 60
                                font.weight: Font.Bold
                                font.letterSpacing: -1.2
                            }

                            Text {
                                text: M3Locale.longDate(clock.date)
                                color: Theme.onSurfaceVariant
                                font.family: Theme.fontFamily
                                font.pixelSize: 14
                            }

                            Item { Layout.fillHeight: true }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                IslandChip {
                                    glyph: Sys.batteryIcon
                                    label: Sys.hasBattery ? Sys.batteryPercent + "%" : "—"
                                    active: Sys.charging
                                }

                                IslandChip {
                                    glyph: Sys.wifiEnabled ? "wifi" : "wifi_off"
                                    label: Sys.wifiEnabled ? "Wi-Fi" : "Sin Wi-Fi"
                                    active: Sys.wifiEnabled
                                    onClicked: Sys.toggleWifi()
                                }

                                IslandChip {
                                    glyph: Sys.volumeIcon
                                    label: Sys.volumePercent + "%"
                                    active: !Sys.muted
                                    onClicked: Sys.toggleMute()
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Layout.topMargin: 8

                                IslandButton {
                                    label: "Centro de control"
                                    primary: true
                                    onClicked: ShellState.openControlCenter(root.screenName)
                                }

                                IslandButton {
                                    label: "Aplicaciones"
                                    onClicked: ShellState.toggleLauncher(root.screenName)
                                }

                                Item { Layout.fillWidth: true }
                            }
                        }
                    }

                    // ---------------------------------------- página 1: pantalla
                    Item {
                        width: deck.width
                        height: deck.height

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 2
                            spacing: 6

                            Text {
                                visible: root.output !== null
                                text: root.output
                                    ? (root.output.make || "")
                                        + (root.output.model ? "  " + root.output.model : "")
                                    : ""
                                color: Theme.onSurfaceVariant
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                            }

                            Text {
                                visible: root.mode !== null
                                text: root.mode
                                    ? root.mode.width + " × " + root.mode.height
                                        + "  ·  " + root.currentHz + " Hz"
                                    : ""
                                color: Theme.onSurface
                                font.family: Theme.fontFamily
                                font.pixelSize: 20
                                font.weight: Font.DemiBold
                            }

                            Item { Layout.preferredHeight: 2 }

                            Text {
                                text: "Resolución"
                                color: Theme.onSurfaceVariant
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                font.weight: Font.Medium
                                font.letterSpacing: 0.8
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: 6

                                Repeater {
                                    model: root.modes

                                    delegate: IslandChip {
                                        readonly property bool selected: root.mode !== null
                                            && root.mode.width === modelData.width
                                            && root.mode.height === modelData.height
                                        label: modelData.width + " × " + modelData.height
                                        active: selected
                                        onClicked: {
                                            Niri.setOutputMode(root.screenName,
                                                               modelData.width,
                                                               modelData.height,
                                                               modelData.hz);
                                        }
                                    }
                                }
                            }

                            Text {
                                visible: root.rates.length > 0
                                text: "Frecuencia"
                                color: Theme.onSurfaceVariant
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                font.weight: Font.Medium
                                font.letterSpacing: 0.8
                                Layout.topMargin: 2
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: 6

                                Repeater {
                                    model: root.rates

                                    delegate: IslandChip {
                                        readonly property bool selected: root.currentHz === modelData
                                        label: modelData + " Hz"
                                        active: selected
                                        onClicked: {
                                            if (root.mode) {
                                                Niri.setOutputMode(root.screenName,
                                                                   root.mode.width,
                                                                   root.mode.height,
                                                                   modelData);
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                text: "Escala"
                                color: Theme.onSurfaceVariant
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                font.weight: Font.Medium
                                font.letterSpacing: 0.8
                                Layout.topMargin: 2
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: 6

                                Repeater {
                                    model: root.scales

                                    delegate: IslandChip {
                                        readonly property bool selected:
                                            Math.round(root.currentScale * 100) === modelData
                                        label: modelData + "%"
                                        active: selected
                                        onClicked: Niri.setOutputScale(root.screenName, modelData / 100)
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                IslandChip {
                                    visible: root.output !== null
                                        && root.output.vrr_supported === true
                                    glyph: "tune"
                                    label: "VRR"
                                    active: root.output !== null && root.output.vrr_enabled === true
                                    onClicked: {
                                        if (root.output)
                                            Niri.setOutputVrr(root.screenName, !root.output.vrr_enabled);
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: root.output === null
                                        ? "Sin datos del monitor"
                                        : (root.output.vrr_enabled
                                            ? "Frecuencia variable activa"
                                            : "Frecuencia fija")
                                    color: Theme.onSurfaceVariant
                                    elide: Text.ElideRight
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                }
                            }
                        }
                    }

                    // ---------------------------------------- página 2: sistema
                    Item {
                        width: deck.width
                        height: deck.height

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 2
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                M3Icon {
                                    glyph: Sys.volumeIcon
                                    size: 19
                                    color: Theme.onSurfaceVariant
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: "Volumen"
                                    color: Theme.onSurface
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12.5
                                }

                                IslandChip {
                                    glyph: "remove"
                                    onClicked: Sys.stepVolume(-0.05)
                                }

                                Text {
                                    text: Sys.volumePercent + "%"
                                    color: Theme.onSurface
                                    horizontalAlignment: Text.AlignHCenter
                                    Layout.preferredWidth: 38
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                }

                                IslandChip {
                                    glyph: "add"
                                    onClicked: Sys.stepVolume(0.05)
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                visible: Sys.hasBrightness

                                M3Icon {
                                    glyph: "brightness_6"
                                    size: 19
                                    color: Theme.onSurfaceVariant
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: "Brillo"
                                    color: Theme.onSurface
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12.5
                                }

                                IslandChip {
                                    glyph: "remove"
                                    onClicked: Sys.stepBrightness(-5)
                                }

                                Text {
                                    text: Sys.brightness + "%"
                                    color: Theme.onSurface
                                    horizontalAlignment: Text.AlignHCenter
                                    Layout.preferredWidth: 38
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                }

                                IslandChip {
                                    glyph: "add"
                                    onClicked: Sys.stepBrightness(5)
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: Theme.alpha(Theme.outlineVariant, 0.3)
                                Layout.topMargin: 2
                                Layout.bottomMargin: 2
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                IslandChip {
                                    glyph: Sys.wifiEnabled ? "wifi" : "wifi_off"
                                    label: "Wi-Fi"
                                    active: Sys.wifiEnabled
                                    onClicked: Sys.toggleWifi()
                                }

                                IslandChip {
                                    glyph: Sys.bluetoothEnabled ? "bluetooth" : "bluetooth_disabled"
                                    label: "Bluetooth"
                                    active: Sys.bluetoothEnabled
                                    onClicked: Sys.toggleBluetooth()
                                }

                                IslandChip {
                                    visible: Sys.hasBattery
                                    glyph: Sys.batteryIcon
                                    label: Sys.batteryPercent + "%"
                                    active: Sys.charging
                                }

                                Item { Layout.fillWidth: true }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                IslandButton {
                                    label: root.updateLabel
                                    primary: Sys.updatesPending !== 0
                                    onClicked: Sys.updateSystem()
                                }

                                Item { Layout.fillWidth: true }

                                IslandChip {
                                    glyph: "sync"
                                    label: root.checkLabel
                                    active: Sys.checkingUpdates
                                    onClicked: Sys.checkUpdates()
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Item { Layout.fillWidth: true }

                                IslandChip {
                                    glyph: "restart_alt"
                                    label: root.pendingPower === "reboot"
                                        ? "¿Reiniciar?" : "Reiniciar"
                                    active: root.pendingPower === "reboot"
                                    onClicked: root.askPower("reboot")
                                }

                                IslandChip {
                                    glyph: "power_settings_new"
                                    label: root.pendingPower === "poweroff"
                                        ? "¿Apagar?" : "Apagar"
                                    active: root.pendingPower === "poweroff"
                                    onClicked: root.askPower("poweroff")
                                }
                            }

                            Item { Layout.fillHeight: true }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                IslandButton {
                                    label: "Ajustes"
                                    primary: true
                                    onClicked: ShellState.openControlCenter(root.screenName)
                                }

                                IslandButton {
                                    label: "Tienda"
                                    onClicked: Niri.spawn("barco-store")
                                }

                                IslandButton {
                                    label: "Lanzador"
                                    onClicked: ShellState.toggleLauncher(root.screenName)
                                }
                            }
                        }
                    }
                }
            }

            // --------------------------------------------------- paginación
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 22
                spacing: 6

                Repeater {
                    model: 3

                    delegate: Rectangle {
                        width: ShellState.islandPage === index ? 18 : 6
                        height: 6
                        radius: 3
                        color: ShellState.islandPage === index
                            ? Theme.primary
                            : Theme.alpha(Theme.onSurfaceVariant, 0.4)

                        Behavior on width {
                            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                        }
                        Behavior on color {
                            ColorAnimation { duration: 180 }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.goTo(index)
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "Desliza para cambiar de tarjeta"
                    color: Theme.onSurfaceVariant
                    font.family: Theme.fontFamily
                    font.pixelSize: 9.5
                }
            }
        }
    }

    WheelHandler {
        onWheel: (event) => {
            const dy = event.angleDelta.y;
            if (dy === 0)
                return;
            if (dy < 0)
                root.goTo(ShellState.islandPage + 1);
            else
                root.goTo(ShellState.islandPage - 1);
            event.accepted = true;
        }
    }
}
