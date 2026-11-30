import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs
import qs.components

// workspace chips for one monitor, the active one is raised in peach and the rest sit flat
// a workspace only exists while it has windows or focus
RowLayout {
    id: root

    required property var monitorScreen
    readonly property var monitor: Hyprland.monitorFor(monitorScreen)

    spacing: 4

    Repeater {
        model: Hyprland.workspaces.values
            .filter(w => w.id > 0 && w.monitor && root.monitor && w.monitor.name === root.monitor.name)
            .sort((a, b) => a.id - b.id)

        BrutalBox {
            id: chip

            required property var modelData

            implicitWidth: 28
            implicitHeight: 28
            radius: 8
            shadow: 2
            flat: !modelData.active
            fill: Theme.accent
            pressed: area.pressed

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: chip.flat ? -2 : 0
                text: chip.modelData.name
                color: Theme.ink
                font.family: Theme.font
                font.pixelSize: 12
                font.weight: Font.Bold
            }

            Rectangle {
                visible: chip.flat
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 3
                width: 10
                height: 3
                radius: 2
                color: Theme.ink
            }

            MouseArea {
                id: area
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: chip.modelData.activate()
            }
        }
    }
}
