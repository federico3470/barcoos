import QtQuick
import "../services"

// Reusable tonal M3 surface.
Rectangle {
    id: root

    property int tonalElevation: 2
    property bool outlined: true

    radius: 24
    color: Theme.surfaceContainerHigh
    border.width: outlined ? 1 : 0
    border.color: Theme.alpha(Theme.outlineVariant, 0.35)
}
