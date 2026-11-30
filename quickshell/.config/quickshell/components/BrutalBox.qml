import QtQuick
import qs

// the basic tile, a bordered face over a hard ink shadow and children go inside the face
// pressed slides the face into its shadow and flat drops the border and shadow
Item {
    id: root

    property color fill: Theme.paper
    property int shadow: Theme.shadow
    property int radius: Theme.radius
    property bool pressed: false
    property bool flat: false
    default property alias content: face.data

    Rectangle {
        visible: !root.flat && root.shadow > 0
        x: root.shadow
        y: root.shadow
        width: root.width
        height: root.height
        radius: root.radius
        color: Theme.ink
    }

    Rectangle {
        id: face

        readonly property int offset: root.pressed && !root.flat ? root.shadow : 0

        x: offset
        y: offset
        width: root.width
        height: root.height
        radius: root.radius
        color: root.flat ? "transparent" : root.fill
        border.width: root.flat ? 0 : Theme.border
        border.color: Theme.ink

        Behavior on x {
            NumberAnimation { duration: 60 }
        }
        Behavior on y {
            NumberAnimation { duration: 60 }
        }
    }
}
