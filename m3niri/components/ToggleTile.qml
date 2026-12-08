import QtQuick
import "../services"

// Pixel-style quick settings tile.
Rectangle {
    id: root

    property string icon: "wifi"
    property string label: "Wi-Fi"
    property string sublabel: ""
    property bool active: false
    property bool busy: false

    signal clicked()

    implicitHeight: 78
    radius: 24
    color: root.active ? Theme.primaryContainer : Theme.surfaceContainerHigh
    border.width: 1
    border.color: root.active
        ? Theme.alpha(Theme.primary, 0.22)
        : Theme.alpha(Theme.outlineVariant, 0.28)

    readonly property color fg: root.active
        ? Theme.onPrimaryContainer : Theme.onSurface

    scale: mouse.containsMouse ? 1.012 : 1.0
    Behavior on scale {
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: root.fg
        opacity: mouse.containsMouse ? 0.05 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    M3Icon {
        id: iconItem
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 16
        anchors.topMargin: 13
        glyph: root.icon
        size: 22
        color: root.fg
        filled: root.active

        RotationAnimation on rotation {
            running: root.busy
            from: 0
            to: 360
            duration: 900
            loops: Animation.Infinite
        }
    }

    Rectangle {
        visible: root.active
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: 14
        anchors.topMargin: 14
        width: 7
        height: 7
        radius: 4
        color: Theme.primary
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 16
        anchors.rightMargin: 14
        anchors.bottomMargin: 12
        spacing: 1

        Text {
            width: parent.width
            text: root.label
            color: root.fg
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.Medium
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            text: root.sublabel
            color: root.active
                ? Theme.alpha(Theme.onPrimaryContainer, 0.72)
                : Theme.onSurfaceVariant
            font.family: Theme.fontFamily
            font.pixelSize: 10
            elide: Text.ElideRight
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
