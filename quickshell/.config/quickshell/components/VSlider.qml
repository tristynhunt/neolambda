import QtQuick
import qs

// vertical slider for a 0 to 1 value, drag or scroll it and handle moved to apply
Item {
    id: root

    property real value: 0
    property color tint: Theme.peach

    signal moved(real value)

    implicitWidth: 30
    implicitHeight: 110

    Rectangle {
        x: 3
        y: 3
        width: root.width
        height: root.height
        radius: 10
        color: Theme.ink
    }

    Rectangle {
        width: root.width
        height: root.height
        radius: 10
        color: Theme.paper
        border.width: Theme.border
        border.color: Theme.ink

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 4
            height: Math.max(0, (parent.height - 8) * Math.min(1, root.value))
            radius: 6
            color: root.tint
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        function setFrom(y: real): void {
            root.moved(Math.max(0, Math.min(1, 1 - (y - 4) / (height - 8))));
        }

        onPressed: mouse => setFrom(mouse.y)
        onPositionChanged: mouse => {
            if (pressed)
                setFrom(mouse.y);
        }
        // 5 percent per wheel notch (120), touchpads send smaller steps and a 0 when the fingers lift
        onWheel: wheel => {
            if (wheel.angleDelta.y !== 0)
                root.moved(Math.max(0, Math.min(1, root.value + wheel.angleDelta.y / 120 * 0.05)));
        }
    }
}
