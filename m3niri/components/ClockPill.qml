import QtQuick
import QtQuick.Layouts
import Quickshell
import "../services"

// Pixel-like status clock. Clicking it opens the control center.
Rectangle {
    id: root

    property string screenName: ""

    implicitHeight: 36
    implicitWidth: row.implicitWidth + 28
    radius: 18
    color: Theme.alpha(Theme.surfaceContainer, 0.92)
    border.width: 1
    border.color: Theme.alpha(Theme.outlineVariant, 0.3)

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: Qt.formatTime(clock.date, "HH:mm")
            color: Theme.onSurface
            font.family: Theme.fontFamily
            font.pixelSize: 15
            font.weight: Font.DemiBold
            font.letterSpacing: 0.2
        }

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            width: 4
            height: 4
            radius: 2
            color: Theme.primary
        }

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: M3Locale.shortDate(clock.date)
            color: Theme.onSurfaceVariant
            font.family: Theme.fontFamily
            font.pixelSize: 10
            font.weight: Font.Medium
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: ShellState.toggleControlCenter(root.screenName)
    }
}
