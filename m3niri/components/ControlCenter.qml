import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import "../services"

// Pixel-style control center: sliders, quick tiles, media and palette picker.
Item {
    id: root

    anchors.fill: parent

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property var player: {
        const ps = Mpris.players.values || [];
        for (let i = 0; i < ps.length; i++) {
            if (ps[i] && ps[i].trackTitle)
                return ps[i];
        }
        return null;
    }

    readonly property string greeting: {
        const h = clock.hours;
        if (h < 12) return "Buenos días";
        if (h < 20) return "Buenas tardes";
        return "Buenas noches";
    }

    readonly property real cardWidth: Math.min(400, root.width - 24)

    Rectangle {
        id: card
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.top: parent.top
        anchors.topMargin: 64
        width: root.cardWidth
        height: content.implicitHeight + 36
        radius: 30
        color: Theme.alpha(Theme.surfaceContainerHigh, 0.98)
        border.width: 1
        border.color: Theme.alpha(Theme.outlineVariant, 0.4)
        opacity: 0
        scale: 0.97
        transformOrigin: Item.Center

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        Column {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 18
            spacing: 12

            // ------------------------------------------------------ header
            Item {
                width: parent.width
                height: 44

                Rectangle {
                    id: avatar
                    width: 42
                    height: 42
                    radius: 21
                    anchors.verticalCenter: parent.verticalCenter
                    gradient: Gradient {
                        GradientStop { position: 0; color: Theme.primaryContainer }
                        GradientStop { position: 1; color: Theme.tertiaryContainer }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: Sys.user.length > 0 ? Sys.user.charAt(0).toUpperCase() : "U"
                        color: Theme.onPrimaryContainer
                        font.family: Theme.fontFamily
                        font.pixelSize: 17
                        font.weight: Font.DemiBold
                    }
                }

                Column {
                    anchors.left: avatar.right
                    anchors.leftMargin: 10
                    anchors.right: actions.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Text {
                        width: parent.width
                        text: root.greeting + ", " + Sys.userName
                        elide: Text.ElideRight
                        color: Theme.onSurface
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.Medium
                    }

                    Text {
                        width: parent.width
                        text: M3Locale.longDate(clock.date)
                        elide: Text.ElideRight
                        color: Theme.onSurfaceVariant
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }
                }

                Row {
                    id: actions
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    IconButton {
                        diameter: 34
                        iconSize: 18
                        icon: "power_settings_new"
                        onClicked: ShellState.openPower(root.width > 0 ? ShellState.activeScreen : "")
                    }

                    IconButton {
                        diameter: 34
                        iconSize: 18
                        icon: "close"
                        onClicked: ShellState.closeAll()
                    }
                }
            }

            // ----------------------------------------------------- sliders
            M3Slider {
                width: parent.width
                icon: Sys.volumeIcon
                value: Sys.volume
                muted: Sys.muted
                onMoved: (v) => Sys.setVolume(v)
                onIconClicked: Sys.toggleMute()
            }

            M3Slider {
                visible: Sys.hasBrightness
                width: parent.width
                height: visible ? implicitHeight : 0
                icon: "brightness_6"
                value: Sys.brightness / 100
                onMoved: (v) => Sys.setBrightness(v * 100)
            }

            // ------------------------------------------------------- tiles
            GridLayout {
                width: parent.width
                columns: 2
                columnSpacing: 10
                rowSpacing: 10

                ToggleTile {
                    Layout.fillWidth: true
                    icon: Sys.wifiEnabled ? "wifi" : "wifi_off"
                    label: "Wi-Fi"
                    sublabel: !Sys.hasWifi
                        ? "No disponible"
                        : (Sys.wifiEnabled ? "Conectado" : "Desactivado")
                    active: Sys.wifiEnabled
                    onClicked: { if (Sys.hasWifi) Sys.toggleWifi(); }
                }

                ToggleTile {
                    Layout.fillWidth: true
                    icon: Sys.bluetoothEnabled ? "bluetooth" : "bluetooth_disabled"
                    label: "Bluetooth"
                    sublabel: !Sys.hasBluetooth
                        ? "No disponible"
                        : (Sys.bluetoothEnabled ? "Activado" : "Desactivado")
                    active: Sys.bluetoothEnabled
                    onClicked: { if (Sys.hasBluetooth) Sys.toggleBluetooth(); }
                }

                ToggleTile {
                    Layout.fillWidth: true
                    icon: Notify.dnd ? "do_not_disturb_on" : "notifications_active"
                    label: "No molestar"
                    sublabel: Notify.dnd ? "Avisos silenciados" : "Avisos activos"
                    active: Notify.dnd
                    onClicked: Notify.toggleDnd()
                }

                ToggleTile {
                    Layout.fillWidth: true
                    icon: Theme.darkMode ? "dark_mode" : "light_mode"
                    label: "Modo oscuro"
                    sublabel: Theme.darkMode ? "Activado" : "Desactivado"
                    active: Theme.darkMode
                    onClicked: Theme.toggleMode()
                }
            }

            // ------------------------------------------------------- media
            MediaCard {
                width: parent.width
                visible: root.player !== null
                height: visible ? implicitHeight : 0
                player: root.player
            }

            // ------------------------------------------------------ accent
            Item {
                width: parent.width
                height: 38

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Color de acento"
                    color: Theme.onSurfaceVariant
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.Medium
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Repeater {
                        model: Theme.accents

                        Item {
                            id: swatch
                            required property var modelData

                            width: 26
                            height: 26

                            readonly property bool selected:
                                !Theme.fromWallpaper &&
                                Theme.seed.toLowerCase() === modelData.color.toLowerCase()

                            Rectangle {
                                anchors.centerIn: parent
                                width: 20
                                height: 20
                                radius: 10
                                color: swatch.modelData.color
                                border.width: 2
                                border.color: Theme.alpha(Theme.surface, 0.9)
                                scale: swatch.selected ? 1.14 : 1.0
                                Behavior on scale {
                                    NumberAnimation { duration: 180; easing.type: Easing.OutBack }
                                }
                            }

                            Rectangle {
                                anchors.centerIn: parent
                                width: 28
                                height: 28
                                radius: 14
                                color: "transparent"
                                border.width: swatch.selected ? 2 : 0
                                border.color: Theme.primary
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Theme.useSeed(swatch.modelData.color)
                            }
                        }
                    }

                    IconButton {
                        diameter: 30
                        iconSize: 16
                        icon: "wallpaper"
                        visible: Theme.wallpaperPath.length > 0
                        onClicked: Theme.useWallpaper()
                    }
                }
            }
        }

        ParallelAnimation {
            id: openAnimation
            NumberAnimation {
                target: card
                property: "opacity"
                from: 0
                to: 1
                duration: 180
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: card
                property: "scale"
                from: 0.97
                to: 1
                duration: 240
                easing.type: Easing.OutBack
            }
        }

        Component.onCompleted: {
            Notify.unread = 0;
            openAnimation.start();
        }
    }
}
