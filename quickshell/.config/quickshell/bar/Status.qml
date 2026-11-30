import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import qs
import qs.components
import qs.services

// right island, the audio bluetooth network pill, clock pill and notification bell
RowLayout {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink?.audio ?? null
    property bool showDate: false

    spacing: 10

    function tui(cmd: string): void {
        Quickshell.execDetached(["kitty", "--class", "tui-float", "-e", cmd]);
    }

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }


    BrutalBox {
        implicitWidth: icons.implicitWidth + 22
        implicitHeight: 28
        radius: 8
        shadow: 2
        fill: Theme.paper

        RowLayout {
            id: icons
            anchors.centerIn: parent
            spacing: 14

            Glyph {
                icon: !root.audio || root.audio.muted ? "" : root.audio.volume < 0.5 ? "" : ""
                onClicked: root.tui("wiremix")
                onScrolled: delta => {
                    if (root.audio)
                        root.audio.volume = Math.max(0, Math.min(1, root.audio.volume + delta / 120 * 0.05));
                }
            }

            Glyph {
                icon: ""
                opacity: Bluetooth.defaultAdapter?.enabled ? 1 : 0.35
                onClicked: root.tui("bluetui")
            }

            Glyph {
                icon: Net.wired ? "" : ""
                opacity: Net.wired || Net.ssid !== "" ? 1 : 0.35
                onClicked: root.tui(Theme.bin("wifi-tui"))
            }

            // laptops only and needs upower, charge level with a bolt while plugged in
            Row {
                readonly property var bat: UPower.displayDevice
                readonly property real pct: bat?.percentage ?? 0

                visible: bat?.isLaptopBattery ?? false
                spacing: 5

                Glyph {
                    onClicked: Ui.toggleModes()
                    icon: !UPower.onBattery ? "" : parent.pct > 0.85 ? "" : parent.pct > 0.6 ? "" : parent.pct > 0.35 ? "" : parent.pct > 0.15 ? "" : ""
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Math.round(parent.pct * 100) + "%"
                    color: Theme.ink
                    font.family: Theme.font
                    font.pixelSize: 12
                }
            }
        }
    }

    BrutalBox {
        implicitWidth: clockRow.implicitWidth + 18
        implicitHeight: 28
        radius: 8
        shadow: 2
        fill: Theme.peach
        pressed: clockArea.pressed

        RowLayout {
            id: clockRow
            anchors.centerIn: parent
            spacing: 6

            Glyph {
                icon: ""
                interactive: false
                font.pixelSize: 12
            }

            Text {
                text: Qt.formatDateTime(clock.date, root.showDate ? "ddd d MMM" : "h:mm")
                color: Theme.ink
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                font.weight: Font.Bold
                font.italic: root.showDate
            }

            Rectangle {
                visible: !root.showDate
                implicitWidth: ampm.implicitWidth + 6
                implicitHeight: ampm.implicitHeight + 2
                radius: 3
                color: "transparent"
                border.width: 1.5
                border.color: Theme.ink

                Text {
                    id: ampm
                    anchors.centerIn: parent
                    text: Qt.formatDateTime(clock.date, "AP")
                    color: Theme.ink
                    font.family: Theme.font
                    font.pixelSize: 9
                    font.weight: Font.Bold
                }
            }
        }

        MouseArea {
            id: clockArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.showDate = !root.showDate
        }
    }

    // click toggles do not disturb, the badge counts notifications not dismissed yet
    IconButton {
        icon: Notifs.dnd ? "\uf1f6" : "\uf0f3"
        fill: Theme.rose
        onClicked: Notifs.dnd = !Notifs.dnd

        Rectangle {
            visible: Notifs.history.length > 0
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: -5
            width: Math.max(16, count.implicitWidth + 8)
            height: 16
            radius: 8
            color: Theme.accent
            border.width: 1.5
            border.color: Theme.ink

            Text {
                id: count
                anchors.centerIn: parent
                text: Notifs.history.length
                color: Theme.ink
                font.family: Theme.font
                font.pixelSize: 9
                font.weight: Font.Bold
                font.italic: true
            }
        }
    }
}
