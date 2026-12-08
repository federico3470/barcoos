import QtQuick
import Quickshell
import "../services"

// Focused window chip: app icon + title, with a soft M3 surface.
Rectangle {
    id: root

    readonly property var win: Niri.focusedWindow
    readonly property string title: win && win.title ? win.title : ""
    readonly property string appId: win && win.app_id ? win.app_id : ""
    readonly property string iconName: Niri.appIcon(appId)

    visible: title.length > 0
    implicitHeight: 36
    width: Math.min(row.implicitWidth + 24, 240)
    radius: 18
    color: Theme.alpha(Theme.surfaceContainerHigh, 0.9)
    border.width: 1
    border.color: Theme.alpha(Theme.outlineVariant, 0.3)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Item {
            width: 18
            height: 18

            Image {
                anchors.centerIn: parent
                visible: root.iconName.length > 0
                source: root.iconName.length > 0
                    ? Quickshell.iconPath(root.iconName, "application-x-executable")
                    : ""
                sourceSize.width: 18
                sourceSize.height: 18
                width: 18
                height: 18
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            M3Icon {
                anchors.centerIn: parent
                visible: root.iconName.length === 0
                glyph: "window"
                size: 17
                color: Theme.onSurfaceVariant
            }
        }

        Item {
            width: Math.min(titleText.implicitWidth, 188)
            height: 18

            Text {
                id: titleText
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                text: root.title
                elide: Text.ElideRight
                color: Theme.onSurface
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }
    }
}
