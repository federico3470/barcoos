import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import "../services"

// Status notifier icons in a compact tonal pill.
Rectangle {
    id: root

    readonly property var items: (SystemTray.items.values || []).slice(0, 4)

    visible: items.length > 0
    implicitHeight: 36
    implicitWidth: row.implicitWidth + 10
    radius: 18
    color: Theme.alpha(Theme.surfaceContainer, 0.92)
    border.width: 1
    border.color: Theme.alpha(Theme.outlineVariant, 0.3)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 1

        Repeater {
            model: root.items

            Item {
                id: slot
                required property var modelData

                width: 26
                height: 26

                Rectangle {
                    anchors.fill: parent
                    radius: 13
                    color: Theme.onSurface
                    opacity: hover.containsMouse ? 0.08 : 0
                    Behavior on opacity { NumberAnimation { duration: 120 } }
                }

                Image {
                    anchors.centerIn: parent
                    source: slot.modelData.icon
                        ? Quickshell.iconPath(slot.modelData.icon, "application-x-executable")
                        : ""
                    sourceSize.width: 17
                    sourceSize.height: 17
                    width: 17
                    height: 17
                    smooth: true
                    fillMode: Image.PreserveAspectFit
                }

                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton)
                            slot.modelData.secondaryActivate();
                        else
                            slot.modelData.activate();
                    }
                    onWheel: (wheel) => {
                        slot.modelData.scroll(wheel.angleDelta.y > 0 ? 1 : -1);
                    }
                }
            }
        }
    }
}
