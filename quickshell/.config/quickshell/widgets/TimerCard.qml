import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components

// pomodoro (25 5 15 minutes with a notification at the end) or a plain stopwatch
BrutalBox {
    id: root

    property string mode: "pomodoro"   // pomodoro | stopwatch
    property string phase: "focus"     // focus | break | long
    readonly property var lengths: ({
            focus: 25 * 60,
            break: 5 * 60,
            long: 15 * 60
        })
    readonly property var labels: ({
            focus: "focus session",
            break: "short break",
            long: "long break"
        })
    property int remaining: lengths.focus
    property int elapsed: 0
    property bool running: false

    function setPhase(p: string): void {
        phase = p;
        running = false;
        remaining = lengths[p];
    }

    function reset(): void {
        running = false;
        elapsed = 0;
        remaining = lengths[phase];
    }

    // focus goes to a short break, every break goes back to focus
    function skip(): void {
        setPhase(phase === "focus" ? "break" : "focus");
    }

    function fmt(s: int): string {
        const h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60), r = s % 60;
        const mm = (m < 10 ? "0" : "") + m + ":" + (r < 10 ? "0" : "") + r;
        return h > 0 ? h + ":" + mm : mm;
    }

    fill: Theme.paper

    Timer {
        interval: 1000
        repeat: true
        running: root.running
        onTriggered: {
            if (root.mode === "stopwatch") {
                root.elapsed++;
            } else if (root.remaining > 1) {
                root.remaining--;
            } else {
                root.remaining = 0;
                root.running = false;
                const focus = root.phase === "focus";
                Quickshell.execDetached(["notify-send", "-a", "Pomodoro", focus ? "Focus session done" : "Break's over", focus ? "Time for a break." : "Back to it."]);
            }
        }
    }

    component Chip: BrutalBox {
        id: chip

        property string label
        property bool selected
        property color tint: Theme.accent

        signal clicked

        implicitWidth: chipText.implicitWidth + 22
        implicitHeight: 24
        radius: 12
        shadow: selected ? 2 : 0
        fill: selected ? tint : Theme.paper
        pressed: chipArea.pressed

        Text {
            id: chipText
            anchors.centerIn: parent
            text: chip.label
            color: Theme.ink
            font.family: Theme.font
            font.pixelSize: 11
            font.weight: Font.Bold
        }

        MouseArea {
            id: chipArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: chip.clicked()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 10

            Chip {
                label: "Pomodoro"
                selected: root.mode === "pomodoro"
                tint: Theme.sage
                onClicked: {
                    root.mode = "pomodoro";
                    root.reset();
                }
            }

            Chip {
                label: "Stopwatch"
                selected: root.mode === "stopwatch"
                tint: Theme.sage
                onClicked: {
                    root.mode = "stopwatch";
                    root.reset();
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            // fixed width since a childs fillWidth would make this column grab the whole row
            ColumnLayout {
                Layout.fillWidth: false
                Layout.preferredWidth: 78
                spacing: 8
                opacity: root.mode === "pomodoro" ? 1 : 0.3
                enabled: root.mode === "pomodoro"

                Repeater {
                    model: [["focus", "Focus"], ["break", "Break"], ["long", "Long"]]

                    Chip {
                        required property var modelData

                        Layout.fillWidth: true
                        label: modelData[1]
                        selected: root.phase === modelData[0]
                        tint: Theme.rose
                        onClicked: root.setPhase(modelData[0])
                    }
                }
            }

            // the time in a rose ring
            BrutalBox {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 22
                fill: Theme.rose

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 8
                    radius: 16
                    color: Theme.paper
                    border.width: Theme.border
                    border.color: Theme.ink

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: root.fmt(root.mode === "pomodoro" ? root.remaining : root.elapsed)
                            color: Theme.ink
                            font.family: Theme.font
                            font.pixelSize: 34
                            font.weight: Font.Bold
                        }

                        Caption {
                            Layout.alignment: Qt.AlignHCenter
                            text: "• " + (root.mode === "pomodoro" ? root.labels[root.phase] : "stopwatch") + " •"
                            color: "#C4473A"
                        }
                    }
                }
            }

            ColumnLayout {
                spacing: 10

                IconButton {
                    icon: ""
                    fill: Theme.lavender
                    onClicked: root.reset()
                }

                IconButton {
                    icon: root.running ? "" : ""
                    fill: Theme.salmon
                    onClicked: root.running = !root.running
                }

                IconButton {
                    icon: ""
                    fill: Theme.butter
                    enabled: root.mode === "pomodoro"
                    opacity: enabled ? 1 : 0.3
                    onClicked: root.skip()
                }
            }
        }
    }
}
