import QtQuick
import qs

// small square button with one nerd font glyph in it
BrutalBox {
    id: root

    property string icon

    signal clicked

    implicitWidth: 28
    implicitHeight: 28
    radius: 8
    shadow: 2
    pressed: area.pressed

    Text {
        anchors.centerIn: parent
        text: root.icon
        color: Theme.ink
        font.family: Theme.iconFont
        font.pixelSize: 14
    }

    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
