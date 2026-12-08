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
    color: "transparent"
    border.width: 1
    border.color: root.open ? Theme.alpha(Theme.primary, 0.55) : Theme.glassBorder
    gradient: Gradient {
        GradientStop {
            position: 0.0
            color: root.open
                ? Qt.rgba(Theme.glassTop.r, Theme.glassTop.g, Theme.glassTop.b,
                          Math.min(1, Theme.glassTop.a + 0.1))
                : Theme.glassTop
        }
        GradientStop { position: 1.0; color: Theme.glassBottom }
    }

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

    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 1
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        height: 1
        radius: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.5; color: Theme.glassSheen }
            GradientStop { position: 1.0; color: "transparent" }
        }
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
