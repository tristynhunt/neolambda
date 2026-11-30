import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components

// power menu from super escape or the bars power button
// arrows or tab then enter, the underlined letter or a click, esc closes
LazyLoader {
    active: Ui.powerOpen

    Overlay {
        id: overlay

        readonly property var actions: [
            {
                label: "Lock",
                key: "l",
                icon: "",
                tint: Theme.lavender,
                cmd: ["sh", "-c", "pidof hyprlock || hyprlock"]
            },
            {
                label: "Suspend",
                key: "s",
                icon: "",
                tint: Theme.sky,
                cmd: ["systemctl", "suspend"]
            },
            {
                label: "Log out",
                key: "o",
                icon: "",
                tint: Theme.sage,
                cmd: ["hyprctl", "dispatch", "hl.dsp.exit()"]
            },
            {
                label: "Reboot",
                key: "r",
                icon: "",
                tint: Theme.butter,
                cmd: ["systemctl", "reboot"]
            },
            {
                label: "Shut down",
                key: "d",
                icon: "",
                tint: Theme.salmon,
                cmd: ["systemctl", "poweroff"]
            }
        ]
        property int current: 0

        function run(i: int): void {
            const cmd = actions[i].cmd;
            Ui.powerOpen = false;
            Quickshell.execDetached(cmd);
        }

        // Log out with key o becomes L<u>o</u>g out
        function underline(label: string, key: string): string {
            const i = label.toLowerCase().indexOf(key);
            return label.slice(0, i) + "<u>" + label[i] + "</u>" + label.slice(i + 1);
        }

        onDismissed: Ui.powerOpen = false

        BrutalBox {
            anchors.centerIn: parent
            width: tiles.implicitWidth + 40
            height: tiles.implicitHeight + 40
            fill: Theme.cream

            MouseArea {
                anchors.fill: parent
            }

            RowLayout {
                id: tiles

                anchors.centerIn: parent
                spacing: 16

                Repeater {
                    model: overlay.actions

                    BrutalBox {
                        id: tile

                        required property var modelData
                        required property int index
                        readonly property bool current: overlay.current === index

                        implicitWidth: 104
                        implicitHeight: 104
                        shadow: current ? 4 : 2
                        fill: current ? modelData.tint : Theme.paper
                        pressed: area.pressed

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 10

                            Glyph {
                                Layout.alignment: Qt.AlignHCenter
                                icon: tile.modelData.icon
                                interactive: false
                                font.pixelSize: 26
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: overlay.underline(tile.modelData.label, tile.modelData.key)
                                textFormat: Text.StyledText
                                color: Theme.ink
                                font.family: Theme.font
                                font.pixelSize: 12
                                font.weight: Font.Bold
                            }
                        }

                        MouseArea {
                            id: area

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: overlay.current = tile.index
                            onClicked: overlay.run(tile.index)
                        }
                    }
                }
            }
        }

        Item {
            focus: true
            Component.onCompleted: forceActiveFocus()
            Keys.onPressed: event => {
                const n = overlay.actions.length;
                if (event.key === Qt.Key_Escape) {
                    Ui.powerOpen = false;
                } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) {
                    overlay.current = (overlay.current + n - 1) % n;
                } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) {
                    overlay.current = (overlay.current + 1) % n;
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                    overlay.run(overlay.current);
                } else {
                    const i = overlay.actions.findIndex(a => a.key === event.text.toLowerCase());
                    if (i >= 0)
                        overlay.run(i);
                }
                event.accepted = true;
            }
        }
    }
}
