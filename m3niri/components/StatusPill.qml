import QtQuick
import "../services"

// Wi-Fi / volume / battery cluster. Click opens the control center.
Rectangle {
    id: root

    property string screenName: ""

    implicitHeight: 36
    implicitWidth: row.implicitWidth + 24
    radius: 18
    color: Theme.alpha(Theme.surfaceContainer, 0.92)
    border.width: 1
    border.color: Theme.alpha(Theme.outlineVariant, 0.3)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 9

        Item {
            width: 16
            height: 16
            visible: Sys.hasWifi

            M3Icon {
                anchors.centerIn: parent
                glyph: Sys.wifiEnabled ? "wifi" : "wifi_off"
                size: 16
                color: Sys.wifiEnabled ? Theme.onSurface : Theme.onSurfaceVariant
            }
        }

        Item {
            width: 16
            height: 16

            M3Icon {
                anchors.centerIn: parent
                glyph: Sys.volumeIcon
                size: 16
                color: Sys.muted ? Theme.onSurfaceVariant : Theme.onSurface
            }
        }

        Item {
            width: Sys.hasBattery
                ? batteryText.implicitWidth + 17 + (Sys.charging ? 14 : 0) + 4
                : 16
            height: 16

            M3Icon {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                glyph: Sys.batteryIcon
                size: 16
                color: Sys.hasBattery && Sys.batteryPercent <= 15
                    ? Theme.error : Theme.onSurface
            }

            M3Icon {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                visible: Sys.charging
                glyph: "bolt"
                size: 12
                color: Theme.primary
            }

            Text {
                id: batteryText
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: Sys.hasBattery
                text: Sys.batteryPercent + "%"
                color: Theme.onSurfaceVariant
                font.family: Theme.fontFamily
                font.pixelSize: 10
                font.weight: Font.Medium
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: ShellState.toggleControlCenter(root.screenName)
    }
}
