import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import qs
import qs.components

// volume and brightness popup at the bottom of the focused monitor
// shows when the default outputs volume mute or device changes, or when the brightness keys
// run qs ipc call osd brightness, clicks go straight through it
Scope {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink?.audio ?? null
    property bool shown: false
    property bool armed: false   // ignore the changes that come in while pipewire connects
    property string mode: "volume" // or brightness, whichever changed last
    property real level: 0         // brightness from 0 to 1

    function show(): void {
        shown = true;
        hideTimer.restart();
    }

    function poke(): void {
        if (!armed)
            return;
        mode = "volume";
        show();
    }

    IpcHandler {
        target: "osd"

        function brightness(): void {
            bright.running = true;
        }
    }

    Process {
        id: bright
        command: ["brightnessctl", "-m", "-e4"] // same curve the keys step along
        stdout: StdioCollector {
            id: brightOut
            onStreamFinished: {
                const pct = parseInt(brightOut.text.split(",")[3]); // device,class,current,percent%,max
                if (isNaN(pct))
                    return;
                root.level = pct / 100;
                root.mode = "brightness";
                root.show();
            }
        }
    }

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    Timer {
        interval: 2000
        running: true
        onTriggered: root.armed = true
    }

    Timer {
        id: hideTimer
        interval: 1400
        onTriggered: root.shown = false
    }

    Connections {
        target: root.audio
        function onVolumesChanged() {
            root.poke();
        }
        function onMutedChanged() {
            root.poke();
        }
    }

    Connections {
        target: Pipewire
        function onDefaultAudioSinkChanged() {
            root.poke();
        }
    }

    LazyLoader {
        active: root.shown

        PanelWindow {
            screen: Ui.focusedScreen()
            anchors.bottom: true
            margins.bottom: 80
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: 304
            implicitHeight: 64
            color: "transparent"
            mask: Region {}
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "neo-osd"

            BrutalBox {
                anchors.fill: parent
                anchors.rightMargin: Theme.shadow
                anchors.bottomMargin: Theme.shadow
                fill: Theme.cream

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    spacing: 12

                    Glyph {
                        interactive: false
                        font.pixelSize: 18
                        icon: root.mode === "brightness" ? "" : !root.audio || root.audio.muted ? "" : root.audio.volume < 0.5 ? "" : ""
                    }

                    // chunky track, the fill goes grey when muted
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 16
                        radius: 8
                        color: Theme.paper
                        border.width: Theme.border
                        border.color: Theme.ink

                        Rectangle {
                            x: 3
                            y: 3
                            height: parent.height - 6
                            width: Math.max(0, (parent.width - 6) * Math.min(1, root.mode === "brightness" ? root.level : (root.audio?.volume ?? 0)))
                            radius: 5
                            color: root.mode === "volume" && root.audio?.muted ? Theme.muted : Theme.accent
                        }
                    }

                    Text {
                        Layout.preferredWidth: 42
                        horizontalAlignment: Text.AlignRight
                        text: Math.round((root.mode === "brightness" ? root.level : (root.audio?.volume ?? 0)) * 100) + "%"
                        color: Theme.ink
                        font.family: Theme.font
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        font.italic: true
                    }
                }
            }
        }
    }
}
