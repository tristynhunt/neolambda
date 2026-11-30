import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs

// now playing card with cover art, title, artist, cava bars, times and controls
// the control panel and desktop widgets both use it
BrutalBox {
    id: root

    readonly property var players: Mpris.players.values
    readonly property var player: players.find(p => p.isPlaying) ?? players[0] ?? null
    readonly property bool playing: player?.isPlaying ?? false
    // only true while cava hears sound here, not when paused or playing on another device
    readonly property bool live: bars.some(v => v > 0.02)
    property var bars: []
    readonly property var barColors: [Theme.salmon, Theme.rose, Theme.peach, Theme.butter, Theme.sage, Theme.sky, Theme.lavender]

    function time(s: real): string {
        if (!(s > 0))
            return "0:00";
        const m = Math.floor(s / 60), r = Math.floor(s % 60);
        return m + ":" + (r < 10 ? "0" : "") + r;
    }

    fill: Theme.paper

    // mpris doesnt push position updates so nudge it once a second while playing
    Timer {
        running: root.playing
        interval: 1000
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    Process {
        running: root.playing && root.visible
        command: ["cava", "-p", Quickshell.shellDir + "/cava-raw.conf"]
        stdout: SplitParser {
            onRead: data => root.bars = data.split(";").filter(v => v !== "").map(v => parseInt(v) / 100)
        }
        onRunningChanged: if (!running) root.bars = []
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 16

        // cover art in a bordered tile with its own shadow
        BrutalBox {
            Layout.preferredWidth: parent.height
            Layout.preferredHeight: parent.height
            fill: Theme.cream
            shadow: 3

            ClippingRectangle {
                anchors.fill: parent
                anchors.margins: 2
                radius: Theme.radius - 2
                color: "transparent"

                Image {
                    anchors.fill: parent
                    visible: source != ""
                    source: root.player?.trackArtUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            Glyph {
                anchors.centerIn: parent
                visible: !(root.player?.trackArtUrl)
                icon: ""
                interactive: false
                font.pixelSize: 26
                color: Theme.muted
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 4

            Text {
                Layout.fillWidth: true
                text: root.player ? (root.player.trackTitle || root.player.identity) : "Nothing playing"
                color: Theme.ink
                font.family: Theme.font
                font.pixelSize: 15
                font.weight: Font.Bold
                elide: Text.ElideRight
            }

            Caption {
                Layout.fillWidth: true
                text: root.player?.trackArtist || (root.player ? root.player.identity : "start some music")
                font.pixelSize: 12
            }

            // cava bars, coloured while theres sound and flat dots otherwise
            Row {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.topMargin: 4
                spacing: 4

                Repeater {
                    model: 18

                    Item {
                        required property int index

                        width: 9
                        height: parent.height

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 9
                            height: Math.max(9, parent.height * Math.min(1, root.bars[index] ?? 0))
                            radius: 4.5
                            color: root.live ? root.barColors[index % root.barColors.length] : Theme.cream
                            border.width: root.live ? 0 : 1.5
                            border.color: Theme.muted

                            Behavior on height {
                                NumberAnimation {
                                    duration: 60
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Caption {
                    text: root.time(root.player?.position ?? 0)
                    font.pixelSize: 11
                }

                Item {
                    Layout.fillWidth: true
                }

                IconButton {
                    icon: ""
                    fill: Theme.cream
                    enabled: root.player?.canGoPrevious ?? false
                    onClicked: root.player.previous()
                }

                IconButton {
                    icon: root.playing ? "" : ""
                    fill: Theme.accent
                    implicitWidth: 34
                    implicitHeight: 34
                    enabled: root.player?.canTogglePlaying ?? false
                    onClicked: root.player.togglePlaying()
                }

                IconButton {
                    icon: ""
                    fill: Theme.cream
                    enabled: root.player?.canGoNext ?? false
                    onClicked: root.player.next()
                }

                Item {
                    Layout.fillWidth: true
                }

                Caption {
                    text: root.time(root.player?.length ?? 0)
                    font.pixelSize: 11
                }
            }
        }
    }
}
