import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import qs
import qs.components

// power mode picker from the laptop power button or clicking the bars battery
// arrows or tab then enter, the underlined letter or a click, esc closes
// needs power-profiles-daemon
LazyLoader {
    active: Ui.modesOpen

    Overlay {
        id: overlay

        readonly property var modes: [
            {
                label: "Power saver",
                key: "s",
                icon: "",
                tint: Theme.sage,
                profile: PowerProfile.PowerSaver
            },
            {
                label: "Balanced",
                key: "b",
                icon: "",
                tint: Theme.sky,
                profile: PowerProfile.Balanced
            },
            {
                label: "Performance",
                key: "p",
                icon: "",
                tint: Theme.salmon,
                profile: PowerProfile.Performance
            }
        ]
        readonly property var bat: UPower.displayDevice
        // starts on the mode in use, hover and arrows move it
        property int current: Math.max(0, modes.findIndex(m => m.profile === PowerProfiles.profile))

        // some cpus dont have a performance mode
        function usable(i: int): bool {
            return modes[i].profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile;
        }

        function run(i: int): void {
            if (!usable(i))
                return;
            PowerProfiles.profile = modes[i].profile;
            Ui.modesOpen = false;
        }

        // Balanced with key b becomes <u>B</u>alanced
        function underline(label: string, key: string): string {
            const i = label.toLowerCase().indexOf(key);
            return label.slice(0, i) + "<u>" + label[i] + "</u>" + label.slice(i + 1);
        }

        onDismissed: Ui.modesOpen = false

        BrutalBox {
            anchors.centerIn: parent
            width: content.implicitWidth + 40
            height: content.implicitHeight + 40
            fill: Theme.cream

            MouseArea {
                anchors.fill: parent
            }

            ColumnLayout {
                id: content

                anchors.centerIn: parent
                spacing: 14

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: "power mode"
                        color: Theme.ink
                        font.family: Theme.font
                        font.pixelSize: 15
                        font.italic: true
                    }

                    Caption {
                        visible: overlay.bat?.isLaptopBattery ?? false
                        text: Math.round((overlay.bat?.percentage ?? 0) * 100) + "% · " + (UPower.onBattery ? "on battery" : "plugged in")
                        color: Theme.ink
                    }
                }

                RowLayout {
                    spacing: 16

                    Repeater {
                        model: overlay.modes

                        BrutalBox {
                            id: tile

                            required property var modelData
                            required property int index
                            readonly property bool current: overlay.current === index
                            readonly property bool active: PowerProfiles.profile === modelData.profile

                            implicitWidth: 120
                            implicitHeight: 112
                            shadow: current ? 4 : 2
                            fill: current ? modelData.tint : Theme.paper
                            pressed: area.pressed
                            opacity: overlay.usable(index) ? 1 : 0.4

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 8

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

                                Caption {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: tile.active ? "in use" : overlay.usable(tile.index) ? " " : "unavailable"
                                    color: Theme.ink
                                }
                            }

                            MouseArea {
                                id: area

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: overlay.usable(tile.index) ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onEntered: overlay.current = tile.index
                                onClicked: overlay.run(tile.index)
                            }
                        }
                    }
                }
            }
        }

        Item {
            focus: true
            Component.onCompleted: forceActiveFocus()
            Keys.onPressed: event => {
                const n = overlay.modes.length;
                if (event.key === Qt.Key_Escape) {
                    Ui.modesOpen = false;
                } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) {
                    overlay.current = (overlay.current + n - 1) % n;
                } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) {
                    overlay.current = (overlay.current + 1) % n;
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                    overlay.run(overlay.current);
                } else {
                    const i = overlay.modes.findIndex(m => m.key === event.text.toLowerCase());
                    if (i >= 0)
                        overlay.run(i);
                }
                event.accepted = true;
            }
        }
    }
}
