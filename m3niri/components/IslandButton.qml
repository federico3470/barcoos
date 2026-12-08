import QtQuick
import "../services"

// Botón grande de la isla.
Rectangle {
    id: root

    property string label: ""
    property bool primary: false

    signal clicked()

    implicitHeight: 36
    implicitWidth: buttonLabel.implicitWidth + 30
    radius: 18
    color: root.primary ? Theme.primary : Theme.surfaceContainerHigh
    border.width: 1
    border.color: root.primary ? Theme.primary : Theme.alpha(Theme.outlineVariant, 0.35)

    scale: mouse.containsMouse ? 1.03 : 1.0
    Behavior on scale {
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }

    Text {
        id: buttonLabel
        anchors.centerIn: parent
        text: root.label
        color: root.primary ? Theme.onPrimary : Theme.onSurface
        font.family: Theme.fontFamily
        font.pixelSize: 12.5
        font.weight: Font.DemiBold
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
