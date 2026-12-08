import QtQuick
import QtQuick.Controls
import Quickshell
import "../services"

// Full-screen app launcher with a Pixel-like search pill and app grid.
Item {
    id: root

    anchors.fill: parent

    property string query: ""
    property int selectedIndex: 0

    onQueryChanged: selectedIndex = 0

    readonly property var apps: {
        const src = DesktopEntries.applications.values || [];
        const needle = root.query.trim().toLowerCase();
        const list = [];
        for (let i = 0; i < src.length; i++) {
            const e = src[i];
            if (!e || e.noDisplay || !e.name)
                continue;
            if (needle.length > 0) {
                const hay = (e.name + " " + (e.genericName || "") + " " +
                             (e.keywords || "") + " " + (e.comment || "")).toLowerCase();
                if (hay.indexOf(needle) === -1)
                    continue;
            }
            list.push(e);
        }
        list.sort((a, b) => a.name.localeCompare(b.name));
        return list;
    }

    function launch(entry) {
        if (!entry)
            return;
        entry.execute();
        ShellState.closeAll();
    }

    function moveSelection(delta) {
        if (apps.length === 0) {
            selectedIndex = 0;
            return;
        }
        selectedIndex = (selectedIndex + delta + apps.length) % apps.length;
        grid.positionViewAtIndex(selectedIndex, GridView.Contain);
    }

    function launchSelected() {
        if (apps.length === 0)
            return;
        const i = Math.max(0, Math.min(apps.length - 1, selectedIndex));
        launch(apps[i]);
    }

    readonly property real cardWidth: Math.min(700, root.width - 100)
    readonly property real cardHeight: Math.min(600, root.height - 140)

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: root.cardWidth
        height: root.cardHeight
        radius: 32
        color: Theme.alpha(Theme.surfaceContainerHigh, 0.98)
        border.width: 1
        border.color: Theme.alpha(Theme.outlineVariant, 0.4)
        opacity: 0
        scale: 0.96
        transformOrigin: Item.Center

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        Column {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            // -------------------------------------------------- search pill
            Rectangle {
                width: parent.width
                height: 58
                radius: 29
                color: Theme.surfaceContainerHighest
                border.width: 1
                border.color: searchField.activeFocus
                    ? Theme.alpha(Theme.primary, 0.6)
                    : Theme.alpha(Theme.outlineVariant, 0.3)

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 17
                    anchors.rightMargin: 10
                    spacing: 12

                    Item {
                        width: 24
                        height: parent.height
                        M3Icon {
                            anchors.centerIn: parent
                            glyph: "search"
                            size: 22
                            color: Theme.onSurfaceVariant
                        }
                    }

                    TextField {
                        id: searchField
                        width: parent.width - 24 - 12 - 62 - 12
                        height: parent.height
                        padding: 0
                        leftPadding: 0
                        rightPadding: 0
                        verticalAlignment: TextInput.AlignVCenter
                        placeholderText: "Buscar aplicaciones…"
                        placeholderTextColor: Theme.onSurfaceVariant
                        color: Theme.onSurface
                        selectionColor: Theme.primary
                        selectedTextColor: Theme.onPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 16
                        background: Item {}
                        onTextChanged: root.query = text

                        Keys.onEscapePressed: ShellState.closeAll()
                        Keys.onReturnPressed: root.launchSelected()
                        Keys.onEnterPressed: root.launchSelected()
                        Keys.onDownPressed: root.moveSelection(1)
                        Keys.onUpPressed: root.moveSelection(-1)
                    }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: 44
                    height: 28
                    radius: 14
                    color: Theme.alpha(Theme.surfaceContainerLow, 0.9)
                    border.width: 1
                    border.color: Theme.alpha(Theme.outlineVariant, 0.4)

                    Text {
                        anchors.centerIn: parent
                        text: "Esc"
                        color: Theme.onSurfaceVariant
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.weight: Font.Medium
                    }
                }
            }

            // ------------------------------------------------------ header
            Item {
                width: parent.width
                height: 28

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "APLICACIONES"
                    color: Theme.onSurfaceVariant
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.4
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.apps.length + " aplicaciones"
                    color: Theme.alpha(Theme.onSurfaceVariant, 0.8)
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }
            }

            // -------------------------------------------------------- grid
            Item {
                width: parent.width
                height: parent.height - 58 - 28 - 12 * 4

                GridView {
                    id: grid
                    anchors.fill: parent
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    cellWidth: width / (width >= 620 ? 5 : 4)
                    cellHeight: 106
                    model: root.apps
                    currentIndex: root.selectedIndex

                    delegate: Item {
                        id: cell
                        required property var modelData
                        required property int index

                        width: grid.cellWidth
                        height: grid.cellHeight

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 5
                            radius: 22
                            readonly property bool selected: cell.index === root.selectedIndex

                            color: selected
                                ? Theme.primaryContainer
                                : Theme.surfaceContainerHighest
                            opacity: (selected || tileMouse.containsMouse) ? 1 : 0
                            border.width: selected ? 1 : 0
                            border.color: Theme.alpha(Theme.primary, 0.45)
                            Behavior on opacity { NumberAnimation { duration: 130 } }
                        }

                        Column {
                            anchors.centerIn: parent
                            spacing: 7

                            Item {
                                width: 48
                                height: 48
                                anchors.horizontalCenter: parent.horizontalCenter

                                Image {
                                    anchors.fill: parent
                                    source: cell.modelData.icon
                                        ? Quickshell.iconPath(cell.modelData.icon, "application-x-executable")
                                        : ""
                                    sourceSize.width: 48
                                    sourceSize.height: 48
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                }

                                M3Icon {
                                    anchors.centerIn: parent
                                    visible: !cell.modelData.icon
                                    glyph: "apps"
                                    size: 30
                                    color: Theme.onSurfaceVariant
                                }
                            }

                            Text {
                                width: grid.cellWidth - 18
                                text: cell.modelData.name
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                maximumLineCount: 1
                                color: cell.index === root.selectedIndex
                                    ? Theme.onPrimaryContainer : Theme.onSurface
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.weight: Font.Medium
                            }
                        }

                        MouseArea {
                            id: tileMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.launch(cell.modelData)
                        }
                    }
                }

                Column {
                    anchors.centerIn: parent
                    visible: root.apps.length === 0
                    spacing: 8

                    M3Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        glyph: "search_off"
                        size: 34
                        color: Theme.onSurfaceVariant
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Sin resultados para \"" + root.query + "\""
                        color: Theme.onSurfaceVariant
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                    }
                }
            }
        }

        ParallelAnimation {
            id: openAnimation
            NumberAnimation {
                target: card
                property: "opacity"
                from: 0
                to: 1
                duration: 200
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: card
                property: "scale"
                from: 0.96
                to: 1
                duration: 260
                easing.type: Easing.OutBack
            }
        }

        Component.onCompleted: {
            openAnimation.start();
            Qt.callLater(function() { searchField.forceActiveFocus(); });
        }
    }
}
