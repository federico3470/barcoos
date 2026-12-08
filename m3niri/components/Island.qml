import QtQuick
import QtQuick.Layouts
import Quickshell
import "../services"

// Pastilla de la isla dinámica: reloj compacto que abre el panel.
Rectangle {
    id: root

    property string screenName: ""

    readonly property bool open: ShellState.islandOpen
        && ShellState.islandScreen === root.screenName

    implicitHeight: 36
    implicitWidth: row.implicitWidth + 34
    radius: 18
    color: root.open ? Qt.rgba(0.05, 0.055, 0.07, 0.97)
                     : Qt.rgba(0.055, 0.06, 0.075, 0.92)
    border.width: 1
    border.color: root.open ? Theme.alpha(Theme.primary, 0.55)
                            : Qt.rgba(1, 1, 1, 0.09)

    Behavior on implicitWidth {
        NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
    }
    Behavior on color {
        ColorAnimation { duration: 200 }
    }
    Behavior on border.color {
        ColorAnimation { duration: 200 }
    }

    scale: mouse.containsMouse ? 1.035 : 1.0
    Behavior on scale {
        NumberAnimation { duration: 240; easing.type: Easing.OutBack }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            width: 6
            height: 6
            radius: 3
            color: Theme.primary

            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { from: 1; to: 0.35; duration: 1700; easing.type: Easing.InOutSine }
                NumberAnimation { from: 0.35; to: 1; duration: 1700; easing.type: Easing.InOutSine }
            }
        }

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: Qt.formatTime(clock.date, "HH:mm")
            color: "#f5f7fa"
            font.family: Theme.fontFamily
            font.pixelSize: 15
            font.weight: Font.DemiBold
            font.letterSpacing: 0.3
        }

        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            width: 1
            height: 12
            color: Qt.rgba(1, 1, 1, 0.14)
        }

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: M3Locale.shortDate(clock.date)
            color: "#b9c0c9"
            font.family: Theme.fontFamily
            font.pixelSize: 10
            font.weight: Font.Medium
        }

        M3Icon {
            Layout.alignment: Qt.AlignVCenter
            glyph: root.open ? "keyboard_arrow_up" : "keyboard_arrow_down"
            size: 14
            color: "#8f97a1"
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: ShellState.toggleIsland(root.screenName)
    }
}
