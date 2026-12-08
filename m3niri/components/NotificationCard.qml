import QtQuick
import Quickshell
import "../services"

// One Material 3 notification popup. Hovering pauses its timeout.
Rectangle {
    id: root

    required property var notification

    readonly property var actions: notification ? notification.actions : []
    readonly property string appIcon: notification && notification.appIcon
        ? notification.appIcon : ""

    implicitHeight: content.implicitHeight + 24
    radius: 24
    color: Theme.alpha(Theme.surfaceContainerHigh, 0.99)
    border.width: 1
    border.color: Theme.alpha(Theme.outlineVariant, 0.4)
    clip: true

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        onClicked: if (root.notification) root.notification.dismiss()
        onEntered: timeout.pause()
        onExited: timeout.resume()
    }

    Column {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        spacing: 5

        Row {
            width: parent.width
            height: 20
            spacing: 8

            Item {
                width: 20
                height: 20
                anchors.verticalCenter: parent.verticalCenter

                Image {
                    anchors.fill: parent
                    visible: root.appIcon.length > 0
                    source: root.appIcon.length > 0
                        ? Quickshell.iconPath(root.appIcon, "application-x-executable")
                        : ""
                    sourceSize.width: 20
                    sourceSize.height: 20
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }

                M3Icon {
                    anchors.centerIn: parent
                    visible: root.appIcon.length === 0
                    glyph: "notifications"
                    size: 18
                    color: Theme.primary
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 20 - 8 - 24
                text: root.notification ? (root.notification.appName || "Notificación") : ""
                elide: Text.ElideRight
                color: Theme.onSurfaceVariant
                font.family: Theme.fontFamily
                font.pixelSize: 10
                font.weight: Font.Medium
            }

            Item {
                width: 22
                height: 22
                anchors.verticalCenter: parent.verticalCenter

                M3Icon {
                    anchors.centerIn: parent
                    glyph: "close"
                    size: 15
                    color: Theme.onSurfaceVariant
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.notification) root.notification.dismiss()
                }
            }
        }

        Text {
            width: parent.width
            text: root.notification ? root.notification.summary : ""
            color: Theme.onSurface
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.DemiBold
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            visible: root.notification && root.notification.body
            text: root.notification ? root.notification.body : ""
            color: Theme.onSurfaceVariant
            font.family: Theme.fontFamily
            font.pixelSize: 11
            wrapMode: Text.WordWrap
            maximumLineCount: 3
            elide: Text.ElideRight
        }

        Row {
            id: actionsRow
            width: parent.width
            height: visible ? 30 : 0
            spacing: 6
            visible: root.actions && root.actions.length > 0

            Repeater {
                model: root.actions

                Rectangle {
                    required property var modelData
                    required property int index

                    visible: index < 2
                    width: visible ? actionText.implicitWidth + 22 : 0
                    height: 28
                    radius: 14
                    color: actionMouse.containsMouse
                        ? Theme.primaryContainer : Theme.surfaceContainerHighest

                    Text {
                        id: actionText
                        anchors.centerIn: parent
                        text: modelData.text
                        color: Theme.onSurface
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        id: actionMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            modelData.invoke();
                            root.notification.dismiss();
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: progress
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        height: 2
        radius: 1
        color: Theme.primary

        NumberAnimation on width {
            id: timeout
            from: root.width > 0 ? root.width : 360
            to: 0
            duration: 5600
            running: true
            onFinished: if (root.notification) root.notification.dismiss()
        }
    }
}
