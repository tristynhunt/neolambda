import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.components

// three floating islands across the top of every screen
// super shift space hides them (qs ipc call bar toggle)
Scope {
    id: root

    property bool shown: true

    IpcHandler {
        target: "bar"

        function toggle(): void {
            root.shown = !root.shown;
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property var modelData

            screen: modelData
            visible: root.shown
            color: "transparent"
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: 60
            exclusionMode: ExclusionMode.Normal
            exclusiveZone: 50
            WlrLayershell.namespace: "neo-bar"

            // left side, power menu and workspaces
            BrutalBox {
                x: 12
                y: 10
                implicitWidth: leftRow.implicitWidth + 16
                implicitHeight: 40
                fill: Theme.cream

                RowLayout {
                    id: leftRow
                    anchors.centerIn: parent
                    spacing: 10

                    IconButton {
                        icon: ""
                        fill: Theme.accent
                        onClicked: Ui.togglePower()
                    }

                    Workspaces {
                        monitorScreen: win.modelData
                    }
                }
            }

            // middle, whats playing
            Media {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 10
            }

            // right side, tray, audio bluetooth and network, clock and notifications
            BrutalBox {
                anchors.right: parent.right
                anchors.rightMargin: 12 + Theme.shadow
                y: 10
                implicitWidth: rightRow.implicitWidth + 16
                implicitHeight: 40
                fill: Theme.cream

                RowLayout {
                    id: rightRow
                    anchors.centerIn: parent
                    spacing: 10

                    Tray {
                        barWindow: win
                    }

                    Status {}
                }
            }
        }
    }
}
