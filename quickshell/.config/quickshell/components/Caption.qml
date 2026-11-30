import QtQuick
import qs

// small muted italic text for labels and secondary bits
Text {
    color: Theme.muted
    font.family: Theme.font
    font.pixelSize: 11
    font.italic: true
    elide: Text.ElideRight
}
