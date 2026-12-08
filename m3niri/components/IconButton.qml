import QtQuick
import M3Shapes
import "../services"

// Circular M3 icon button that can morph into an expressive shape on hover.
Item {
    id: root

    property string icon: "apps"
    property int diameter: 40
    property int iconSize: 20
    property bool active: false
    property bool accent: false
    property bool expressive: false
    property bool interactive: true
    property string tooltip: ""

    signal clicked()

    implicitWidth: diameter
    implicitHeight: diameter

    readonly property bool hovered: mouse.containsMouse
    readonly property color bgColor: (root.active || root.accent)
        ? Theme.primary : Theme.alpha(Theme.surfaceContainerHigh, 0.55)
    readonly property color fgColor: (root.active || root.accent)
        ? Theme.onPrimary : Theme.onSurface

    scale: root.hovered && root.interactive ? 1.04 : 1.0
    Behavior on scale {
        NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
    }

    MaterialShape {
        anchors.fill: parent
        color: root.bgColor
        shape: root.expressive && root.hovered
            ? MaterialShape.Cookie4Sided : MaterialShape.Circle
        animationDuration: 280
        animationEasing: Easing.OutCubic
    }

    MaterialShape {
        anchors.fill: parent
        visible: root.hovered && root.interactive
        color: root.fgColor
        opacity: 0.08
        shape: root.expressive
            ? MaterialShape.Cookie4Sided : MaterialShape.Circle
        animationDuration: 280
    }

    M3Icon {
        anchors.centerIn: parent
        glyph: root.icon
        size: root.iconSize
        color: root.fgColor
        filled: root.active
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        enabled: root.interactive
        onClicked: root.clicked()
    }
}
