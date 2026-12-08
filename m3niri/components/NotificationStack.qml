import QtQuick
import "../services"

// Stacked notification popups, anchored under the bar by ShellScreen.
Item {
    id: root

    implicitHeight: column.implicitHeight

    Column {
        id: column
        width: parent.width
        spacing: 8

        Repeater {
            model: Notify.model

            NotificationCard {
                required property var modelData
                width: column.width
                notification: modelData
            }
        }
    }
}
