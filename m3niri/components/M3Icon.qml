import QtQuick
import "../services"

// Material Symbols Rounded with variable font axes (filled icons included).
Text {
    id: root

    property string glyph: "circle"
    property int size: 20
    property bool filled: false
    property int glyphWeight: 400

    text: root.glyph
    color: Theme.onSurface
    font.family: Theme.iconFont
    font.pixelSize: root.size
    font.weight: root.glyphWeight
    font.variableAxes: ({
        "FILL": root.filled ? 1 : 0,
        "wght": root.glyphWeight,
        "GRAD": 0,
        "opsz": 24
    })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    renderType: Text.QtRendering
    antialiasing: true
}
