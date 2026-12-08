import QtQuick
import Quickshell.Services.Mpris
import "../services"

// Compact "now playing" card used by the control center.
Rectangle {
    id: root

    required property var player

    implicitHeight: 78
    radius: 24
    color: Theme.surfaceContainerHigh
    border.width: 1
    border.color: Theme.alpha(Theme.outlineVariant, 0.3)

    readonly property string artSource: {
        if (!player || !player.artUrl)
            return "";
        const u = String(player.artUrl);
        if (u.indexOf("/") === 0)
            return "file://" + u;
        return u;
    }

    Row {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10

        Rectangle {
            width: 58
            height: 58
            radius: 16
            clip: true
            color: Theme.tertiaryContainer

            Image {
                anchors.fill: parent
                visible: root.artSource.length > 0
                source: root.artSource
                sourceSize.width: 120
                sourceSize.height: 120
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
            }

            M3Icon {
                anchors.centerIn: parent
                visible: root.artSource.length === 0
                glyph: "music_note"
                size: 26
                color: Theme.onTertiaryContainer
            }
        }

        Item {
            // Row has two 10 px gaps: artwork | text | controls.
            width: parent.width - 58 - 104 - 20
            height: 58

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                spacing: 2

                Text {
                    width: parent.width
                    text: root.player && root.player.trackTitle
                        ? root.player.trackTitle : "Sin reproducción"
                    elide: Text.ElideRight
                    color: Theme.onSurface
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }

                Text {
                    width: parent.width
                    text: root.player && root.player.trackArtist
                        ? root.player.trackArtist : ""
                    elide: Text.ElideRight
                    color: Theme.onSurfaceVariant
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                }

                Text {
                    width: parent.width
                    text: root.player && root.player.identity
                        ? root.player.identity : ""
                    elide: Text.ElideRight
                    color: Theme.alpha(Theme.onSurfaceVariant, 0.7)
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                }
            }
        }

        Row {
            width: 104
            height: 58
            spacing: 2

            Item {
                width: 30
                height: 58

                M3Icon {
                    anchors.centerIn: parent
                    glyph: "skip_previous"
                    size: 20
                    color: root.player && root.player.canGoPrevious
                        ? Theme.onSurface : Theme.alpha(Theme.onSurfaceVariant, 0.4)
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: root.player && root.player.canGoPrevious
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.player.previous()
                }
            }

            Rectangle {
                width: 38
                height: 38
                radius: 19
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.primary

                M3Icon {
                    anchors.centerIn: parent
                    glyph: root.player && root.player.isPlaying ? "pause" : "play_arrow"
                    size: 21
                    color: Theme.onPrimary
                    filled: true
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: root.player && root.player.canTogglePlaying
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.player.togglePlaying()
                }
            }

            Item {
                width: 30
                height: 58

                M3Icon {
                    anchors.centerIn: parent
                    glyph: "skip_next"
                    size: 20
                    color: root.player && root.player.canGoNext
                        ? Theme.onSurface : Theme.alpha(Theme.onSurfaceVariant, 0.4)
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: root.player && root.player.canGoNext
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.player.next()
                }
            }
        }
    }

    Rectangle {
        visible: root.player && root.player.length > 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        anchors.bottomMargin: 3
        height: 2
        radius: 1
        color: Theme.alpha(Theme.onSurfaceVariant, 0.2)

        Rectangle {
            width: parent.width * (root.player && root.player.length > 0
                ? Math.max(0, Math.min(1, root.player.position / root.player.length)) : 0)
            height: parent.height
            radius: 1
            color: Theme.primary
        }
    }
}
