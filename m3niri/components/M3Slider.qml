import QtQuick
import QtQuick.Layouts
import "../services"

// Rounded M3 slider with an icon, a tonal track and a percentage readout.
Item {
    id: root

    property real value: 0.5
    property string icon: "volume_up"
    property bool muted: false
    property bool interactive: true
    property color accent: Theme.primary

    signal moved(real value)
    signal iconClicked()

    implicitHeight: 48

    function commit(x, width) {
        if (!root.interactive || width <= 0)
            return;
        const v = Math.max(0, Math.min(1, x / width));
        root.value = v;
        root.moved(v);
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.surfaceContainerHigh
        border.width: 1
        border.color: Theme.alpha(Theme.outlineVariant, 0.28)
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 6
        spacing: 8

        IconButton {
            diameter: 36
            iconSize: 19
            icon: root.muted
                ? "volume_off"
                : (root.icon === "brightness_6" ? "brightness_6" : root.icon)
            interactive: root.interactive
            onClicked: root.iconClicked()
        }

        Item {
            id: track
            Layout.fillWidth: true
            implicitHeight: 24

            Rectangle {
                id: trackBg
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 12
                radius: 6
                color: Theme.alpha(Theme.surfaceContainerLowest, 0.55)
            }

            Rectangle {
                id: fill
                anchors.verticalCenter: parent.verticalCenter
                height: 12
                radius: 6
                width: track.width * root.value
                color: root.accent
                Behavior on width {
                    NumberAnimation { duration: 90; easing.type: Easing.OutCubic }
                }
            }

            Rectangle {
                id: handle
                width: 22
                height: 22
                radius: 11
                y: (parent.height - height) / 2
                x: Math.max(0, Math.min(track.width - width,
                                        track.width * root.value - width / 2))
                color: Theme.surface
                border.width: 2
                border.color: root.accent
                Behavior on x {
                    NumberAnimation { duration: 90; easing.type: Easing.OutCubic }
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: root.interactive
                cursorShape: Qt.PointingHandCursor
                onPressed: (mouse) => root.commit(mouse.x, track.width)
                onPositionChanged: (mouse) => {
                    if (pressed)
                        root.commit(mouse.x, track.width);
                }
                onWheel: (wheel) => {
                    const step = wheel.angleDelta.y > 0 ? 0.04 : -0.04;
                    root.commit((root.value + step) * track.width, track.width);
                }
            }
        }

        Text {
            Layout.preferredWidth: 34
            horizontalAlignment: Text.AlignRight
            text: Math.round(root.value * 100) + "%"
            color: Theme.onSurfaceVariant
            font.family: Theme.fontFamily
            font.pixelSize: 11
            font.weight: Font.Medium
        }
    }
}
