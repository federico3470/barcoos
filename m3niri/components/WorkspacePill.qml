import QtQuick
import "../services"

// A row of dots that morphs the focused workspace into a pill, Pixel-style.
Rectangle {
    id: root

    property string output: ""

    readonly property var list: Niri.workspacesFor(output)

    visible: list.length > 0
    implicitHeight: 36
    implicitWidth: row.implicitWidth + 22
    radius: 18
    color: Theme.alpha(Theme.surfaceContainerHigh, 0.9)
    border.width: 1
    border.color: Theme.alpha(Theme.outlineVariant, 0.3)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Repeater {
            model: root.list

            Item {
                required property var modelData
                required property int index

                width: modelData.is_focused ? 24 : 8
                height: 16
                Behavior on width {
                    NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width
                    height: 8
                    radius: 4
                    color: modelData.is_focused
                        ? Theme.primary
                        : (modelData.is_active
                            ? Theme.alpha(Theme.primary, 0.55)
                            : Theme.alpha(Theme.onSurfaceVariant, 0.34))
                    Behavior on color { ColorAnimation { duration: 180 } }
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Niri.focusWorkspace(modelData.idx)
                }
            }
        }
    }
}
