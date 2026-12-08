import QtQuick
import M3Shapes
import "../services"

// Material 3 Expressive session menu with two-step confirmation.
Item {
    id: root

    anchors.fill: parent

    property string pending: ""

    readonly property var actions: [
        { id: "lock",     icon: "lock",              label: "Bloquear",      sub: "Bloquea la sesión",       danger: false },
        { id: "suspend",  icon: "bedtime",           label: "Suspender",     sub: "Ahorra energía",          danger: false },
        { id: "logout",   icon: "logout",            label: "Cerrar sesión", sub: "Salir de niri",           danger: true  },
        { id: "reboot",   icon: "restart_alt",       label: "Reiniciar",     sub: "Reinicia el equipo",      danger: true  },
        { id: "poweroff", icon: "power_settings_new",label: "Apagar",        sub: "Apaga el equipo",         danger: true  }
    ]

    readonly property var shapes: [
        MaterialShape.Circle,
        MaterialShape.Clover4Leaf,
        MaterialShape.Cookie4Sided,
        MaterialShape.Cookie6Sided,
        MaterialShape.Flower
    ]

    function trigger(id) {
        if (id === "logout" || id === "reboot" || id === "poweroff") {
            if (pending !== id) {
                pending = id;
                confirmTimer.restart();
                return;
            }
        }
        pending = "";
        confirmTimer.stop();
        ShellState.closeAll();
        if (id === "lock")
            Sys.lockSession();
        else if (id === "suspend")
            Sys.suspend();
        else if (id === "logout")
            Sys.logout();
        else if (id === "reboot")
            Sys.reboot();
        else if (id === "poweroff")
            Sys.poweroff();
    }

    Timer {
        id: confirmTimer
        interval: 3200
        onTriggered: root.pending = ""
    }

    Rectangle {
        id: card
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        width: 306
        height: content.implicitHeight + 32
        radius: 32
        color: Theme.alpha(Theme.surfaceContainerHigh, 0.98)
        border.width: 1
        border.color: Theme.alpha(Theme.outlineVariant, 0.4)
        opacity: 0
        scale: 0.96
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
            anchors.margins: 16
            spacing: 7

            Item {
                width: parent.width
                height: 42

                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Text {
                        text: "Sesión"
                        color: Theme.onSurface
                        font.family: Theme.fontFamily
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }

                    Text {
                        text: Sys.userName + " · " + (Niri.inNiri ? "niri" : "Wayland")
                        color: Theme.onSurfaceVariant
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }
                }

                IconButton {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    diameter: 32
                    iconSize: 17
                    icon: "close"
                    onClicked: ShellState.closeAll()
                }
            }

            Repeater {
                model: root.actions

                Rectangle {
                    id: row
                    required property var modelData
                    required property int index

                    readonly property bool confirming: root.pending === modelData.id

                    width: parent.width
                    height: 62
                    radius: 24
                    color: confirming
                        ? Theme.errorContainer
                        : (hover.containsMouse
                            ? Theme.surfaceContainerHighest
                            : Theme.surfaceContainer)
                    border.width: 1
                    border.color: confirming
                        ? Theme.alpha(Theme.error, 0.4)
                        : Theme.alpha(Theme.outlineVariant, 0.25)

                    Behavior on color { ColorAnimation { duration: 150 } }

                    MaterialShape {
                        anchors.left: parent.left
                        anchors.leftMargin: 9
                        anchors.verticalCenter: parent.verticalCenter
                        width: 44
                        height: 44
                        shape: root.shapes[row.index % root.shapes.length]
                        color: row.confirming
                            ? Theme.error
                            : (row.modelData.danger
                                ? Theme.tertiaryContainer
                                : Theme.primaryContainer)
                        animationDuration: 320
                        animationEasing: Easing.OutBack
                    }

                    M3Icon {
                        anchors.left: parent.left
                        anchors.leftMargin: 9
                        anchors.verticalCenter: parent.verticalCenter
                        width: 44
                        height: 44
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        glyph: row.modelData.icon
                        size: 21
                        filled: true
                        color: row.confirming
                            ? Theme.onError
                            : (row.modelData.danger
                                ? Theme.onTertiaryContainer
                                : Theme.onPrimaryContainer)
                    }

                    Column {
                        anchors.left: parent.left
                        anchors.leftMargin: 66
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1

                        Text {
                            width: parent.width
                            text: row.confirming ? "Confirmar" : row.modelData.label
                            color: row.confirming ? Theme.onErrorContainer : Theme.onSurface
                            font.family: Theme.fontFamily
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            text: row.confirming
                                ? "Toca otra vez para continuar"
                                : row.modelData.sub
                            color: row.confirming
                                ? Theme.alpha(Theme.onErrorContainer, 0.75)
                                : Theme.onSurfaceVariant
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.trigger(row.modelData.id)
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
                from: 0.96
                to: 1
                duration: 240
                easing.type: Easing.OutBack
            }
        }

        Component.onCompleted: openAnimation.start()
    }
}
