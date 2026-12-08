import QtQuick
import Quickshell
import Quickshell.Wayland
import "../services"

// Floating Material 3 top bar, one per monitor.
PanelWindow {
    id: bar

    required property var screenInfo

    screen: screenInfo
    visible: true
    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: 7
        left: 10
        right: 10
    }
    implicitHeight: 44
    exclusiveZone: 51
    exclusionMode: ExclusionMode.Normal
    color: "transparent"
    focusable: false

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "m3niri-bar"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Item {
        anchors.fill: parent

        Row {
            id: leftCluster
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            IconButton {
                diameter: 38
                iconSize: 20
                icon: "apps"
                accent: true
                expressive: true
                onClicked: ShellState.toggleLauncher(bar.screenInfo.name)
            }

            IconButton {
                diameter: 38
                iconSize: 19
                icon: "grid_view"
                visible: Niri.inNiri || Niri.demo
                onClicked: Niri.toggleOverview()
            }

            WorkspacePill {
                output: bar.screenInfo.name
                height: 36
            }

            WindowChip {
                height: 36
            }
        }

        Island {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            screenName: bar.screenInfo.name
            z: 2
        }

        Row {
            id: rightCluster
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            TrayPill {
                height: 36
            }

            StatusPill {
                screenName: bar.screenInfo.name
                height: 36
            }

            AvatarButton {
                screenName: bar.screenInfo.name
            }
        }
    }
}
