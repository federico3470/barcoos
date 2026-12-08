import QtQuick
import "../services"

// Session avatar. Opens the power menu.
Rectangle {
    id: root

    property string screenName: ""

    implicitWidth: 38
    implicitHeight: 38
    radius: 19
    border.width: 1.5
    border.color: Theme.alpha(Theme.primary, 0.5)
    gradient: Gradient {
        GradientStop { position: 0.0; color: Theme.primaryContainer }
        GradientStop { position: 1.0; color: Theme.tertiaryContainer }
    }

    scale: hover.containsMouse ? 1.05 : 1.0
    Behavior on scale {
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }

    Text {
        anchors.centerIn: parent
        text: Sys.user.length > 0 ? Sys.user.charAt(0).toUpperCase() : "U"
        color: Theme.onPrimaryContainer
        font.family: Theme.fontFamily
        font.pixelSize: 16
        font.weight: Font.DemiBold
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: ShellState.togglePower(root.screenName)
    }
}
