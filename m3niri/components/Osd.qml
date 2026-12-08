import QtQuick
import "../services"

// Bottom-center OSD capsule for volume / brightness.
Rectangle {
    id: root

    implicitWidth: 320
    implicitHeight: 62
    radius: 31
    color: Theme.alpha(Theme.surfaceContainerHighest, 0.98)
    border.width: 1
    border.color: Theme.alpha(Theme.outlineVariant, 0.45)
    opacity: 0
    scale: 0.94
    transformOrigin: Item.Center

    Row {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 16
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        spacing: 12

        Rectangle {
            width: 46
            height: 46
            radius: 23
            anchors.verticalCenter: parent.verticalCenter
            color: ShellState.osdMuted ? Theme.errorContainer : Theme.primaryContainer

            M3Icon {
                anchors.centerIn: parent
                glyph: ShellState.osdMuted ? "volume_off" : ShellState.osdIcon
                size: 23
                filled: true
                color: ShellState.osdMuted ? Theme.onErrorContainer : Theme.onPrimaryContainer
            }
        }

        Column {
            width: parent.width - 46 - 12 - 40
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5

            Text {
                text: ShellState.osdLabel
                color: Theme.onSurface
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
            }

            Rectangle {
                width: parent.width
                height: 8
                radius: 4
                color: Theme.alpha(Theme.surfaceContainerLowest, 0.5)

                Rectangle {
                    width: parent.width * ShellState.osdValue
                    height: parent.height
                    radius: 4
                    color: ShellState.osdMuted ? Theme.error : Theme.primary
                    Behavior on width {
                        NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                    }
                }
            }
        }

        Text {
            width: 40
            anchors.verticalCenter: parent.verticalCenter
            text: ShellState.osdMuted ? "—" : Math.round(ShellState.osdValue * 100) + "%"
            horizontalAlignment: Text.AlignRight
            color: Theme.onSurfaceVariant
            font.family: Theme.fontFamily
            font.pixelSize: 12
            font.weight: Font.Medium
        }
    }

    ParallelAnimation {
        id: showAnimation
        NumberAnimation {
            target: root
            property: "opacity"
            from: 0
            to: 1
            duration: 160
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: root
            property: "scale"
            from: 0.94
            to: 1
            duration: 240
            easing.type: Easing.OutBack
        }
    }

    Component.onCompleted: showAnimation.start()
}
