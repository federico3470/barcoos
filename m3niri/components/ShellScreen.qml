import QtQuick
import Quickshell
import Quickshell.Wayland
import "../services"

// One set of windows per monitor.
Scope {
    id: root

    required property var screenInfo

    Bar {
        screenInfo: root.screenInfo
    }

    // ----------------------------------------------------- dynamic island
    PanelWindow {
        id: islandWindow

        screen: root.screenInfo
        visible: ShellState.islandOpen && ShellState.islandScreen === root.screenInfo.name
        anchors {
            top: true
            left: true
        }
        margins {
            top: 58
            left: Math.max(10, Math.round((root.screenInfo.width - implicitWidth) / 2))
        }
        implicitWidth: 440
        implicitHeight: 404
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        focusable: false

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "m3niri-island"

        Loader {
            anchors.fill: parent
            active: ShellState.islandOpen
            sourceComponent: islandComponent
        }
    }

    Component {
        id: islandComponent
        IslandPanel { screenName: root.screenInfo.name }
    }

    // ------------------------------------------------ modal overlay window
    PanelWindow {
        id: overlay

        screen: root.screenInfo
        visible: ShellState.overlayOpen && ShellState.activeScreen === root.screenInfo.name
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        focusable: true

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "m3niri-overlay"
        // The overlay is modal: grab the keyboard while it is visible so
        // Escape and the launcher search field work right away.
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Rectangle {
            anchors.fill: parent
            color: Theme.scrim
            opacity: 0.38
            Behavior on opacity { NumberAnimation { duration: 160 } }

            MouseArea {
                anchors.fill: parent
                onClicked: ShellState.closeAll()
            }
        }

        Shortcut {
            sequence: "Escape"
            context: Qt.WindowShortcut
            onActivated: ShellState.closeAll()
        }

        Loader {
            anchors.fill: parent
            active: ShellState.launcherOpen
            sourceComponent: launcherComponent
        }

        Loader {
            anchors.fill: parent
            active: ShellState.controlCenterOpen
            sourceComponent: controlCenterComponent
        }

        Loader {
            anchors.fill: parent
            active: ShellState.powerOpen
            sourceComponent: powerComponent
        }
    }

    Component { id: launcherComponent; Launcher {} }
    Component { id: controlCenterComponent; ControlCenter {} }
    Component { id: powerComponent; PowerMenu {} }

    // ----------------------------------------------------------------- OSD
    PanelWindow {
        id: osdWindow

        screen: root.screenInfo
        visible: ShellState.osdVisible && ShellState.osdScreen === root.screenInfo.name
        anchors.bottom: true
        margins.bottom: 70
        implicitWidth: 320
        implicitHeight: 62
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        focusable: false

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "m3niri-osd"

        Loader {
            anchors.fill: parent
            active: ShellState.osdVisible
            sourceComponent: osdComponent
        }
    }

    Component { id: osdComponent; Osd {} }

    // ------------------------------------------------------- notifications
    PanelWindow {
        id: notificationWindow

        readonly property var notifications: Notify.model.values || []

        screen: root.screenInfo
        visible: notifications.length > 0
            && ShellState.focusedOutput === root.screenInfo.name
        anchors {
            top: true
            right: true
        }
        margins {
            top: 60
            right: 12
        }
        implicitWidth: 360
        implicitHeight: stack.implicitHeight
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        focusable: false

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "m3niri-notifications"

        NotificationStack {
            id: stack
            width: parent.width
        }
    }
}
