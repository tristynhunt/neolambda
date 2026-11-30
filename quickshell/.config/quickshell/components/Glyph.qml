import QtQuick
import qs

// a bare nerd font icon you can click or scroll
Text {
    id: root

    property string icon
    property bool interactive: true

    signal clicked
    signal scrolled(int delta)

    text: icon
    color: Theme.ink
    font.family: Theme.iconFont
    font.pixelSize: 15
    opacity: enabled ? 1 : 0.35

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        enabled: root.interactive
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
        onWheel: wheel => {
            if (wheel.angleDelta.y !== 0) // touchpads end every scroll with a 0
                root.scrolled(wheel.angleDelta.y);
        }
    }
}
