import QtQuick
import QtQuick.Layouts
import "../services"

// Chip compacto de la isla (icono opcional + texto, estado activo).
Rectangle {
    id: root

    property string glyph: ""
    property string label: ""
    property bool active: false

    signal clicked()

    implicitHeight: 30
    implicitWidth: chipRow.implicitWidth + 22
    radius: 15
    color: root.active ? Theme.alpha(Theme.primary, 0.24) : Theme.alpha(Theme.surfaceContainerHigh, 0.5)
    border.width: 1
    border.color: root.active ? Theme.alpha(Theme.primary, 0.5) : Theme.glassBorder

    Behavior on color {
        ColorAnimation { duration: 160 }
    }

    RowLayout {
        id: chipRow
        anchors.centerIn: parent
        spacing: 6

        M3Icon {
            visible: root.glyph !== ""
            glyph: root.glyph
            size: 15
            color: root.active ? Theme.primary : Theme.onSurfaceVariant
        }

        Text {
            visible: root.label !== ""
            text: root.label
            color: Theme.onSurface
            font.family: Theme.fontFamily
            font.pixelSize: 11.5
            font.weight: Font.Medium
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
