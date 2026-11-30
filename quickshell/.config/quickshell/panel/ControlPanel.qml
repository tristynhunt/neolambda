import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import qs
import qs.components
import qs.services

// control panel from super alt space (qs ipc call panel toggle)
// profile, apps, clock, weather, volume and mic, specs, now playing, usage and quick links
// esc or clicking outside closes it
LazyLoader {
    active: Ui.panelOpen

    Overlay {
        id: overlay

        readonly property var sink: Pipewire.defaultAudioSink
        readonly property var source: Pipewire.defaultAudioSource
        readonly property int gap: 14

        function run(cmd: var): void {
            Ui.panelOpen = false;
            Quickshell.execDetached(cmd);
        }

        function greeting(): string {
            const h = clock.hours;
            if (h < 5)
                return "Still up? The code will be there tomorrow.";
            if (h < 12)
                return "Fresh morning, good time to ship something.";
            if (h < 17)
                return "Afternoon focus. One thing at a time.";
            if (h < 21)
                return "A peaceful evening, perfect for compiling.";
            return "Winding down. Commit, push, rest.";
        }

        onDismissed: Ui.panelOpen = false

        SystemClock {
            id: clock
            precision: SystemClock.Seconds
        }

        PwObjectTracker {
            objects: [overlay.sink, overlay.source].filter(n => n)
        }

        Item {
            focus: true
            Component.onCompleted: forceActiveFocus()
            Keys.onEscapePressed: Ui.panelOpen = false
        }

        BrutalBox {
            anchors.centerIn: parent
            width: grid.implicitWidth + 36
            height: grid.implicitHeight + 36
            fill: Theme.cream

            MouseArea {
                anchors.fill: parent
            }

            GridLayout {
                id: grid

                anchors.centerIn: parent
                columns: 4
                rowSpacing: overlay.gap
                columnSpacing: overlay.gap

                // ── profile ──────────────────────────────────────────────
                BrutalBox {
                    Layout.row: 0
                    Layout.column: 0
                    Layout.rowSpan: 2
                    Layout.preferredWidth: 180
                    Layout.fillHeight: true

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 8

                        BrutalBox {
                            Layout.alignment: Qt.AlignHCenter
                            implicitWidth: 72
                            implicitHeight: 72
                            fill: Theme.accent

                            Text {
                                anchors.centerIn: parent
                                text: (Quickshell.env("USER") || "?").charAt(0).toUpperCase()
                                color: Theme.ink
                                font.family: Theme.font
                                font.pixelSize: 34
                                font.weight: Font.Bold
                                font.italic: true
                            }
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.topMargin: 4
                            text: Quickshell.env("USER")
                            color: Theme.ink
                            font.family: Theme.font
                            font.pixelSize: 16
                            font.weight: Font.Bold
                        }

                        Caption {
                            Layout.alignment: Qt.AlignHCenter
                            text: Quickshell.env("USER") + "@" + Stats.host
                        }

                        BrutalBox {
                            Layout.alignment: Qt.AlignHCenter
                            implicitWidth: status.implicitWidth + 20
                            implicitHeight: 22
                            radius: 11
                            shadow: 2
                            fill: Net.online ? Theme.sage : Theme.salmon

                            Text {
                                id: status
                                anchors.centerIn: parent
                                text: "● " + (Net.online ? "Online" : "Offline")
                                color: Theme.ink
                                font.family: Theme.font
                                font.pixelSize: 11
                                font.weight: Font.Bold
                            }
                        }
                    }
                }

                // ── clock ────────────────────────────────────────────────
                BrutalBox {
                    Layout.row: 0
                    Layout.column: 1
                    Layout.preferredWidth: 310
                    Layout.preferredHeight: 76

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 18
                        anchors.rightMargin: 18
                        spacing: 12

                        Text {
                            text: Qt.formatDateTime(clock.date, "hh:mm")
                            color: Theme.ink
                            font.family: Theme.font
                            font.pixelSize: 36
                            font.weight: Font.Bold
                        }

                        Caption {
                            Layout.alignment: Qt.AlignBottom
                            Layout.bottomMargin: 18
                            text: Qt.formatDateTime(clock.date, "AP")
                        }

                        Rectangle {
                            implicitWidth: 2
                            implicitHeight: 38
                            color: Theme.ink
                            opacity: 0.25
                        }

                        ColumnLayout {
                            spacing: 2

                            Text {
                                text: Qt.formatDateTime(clock.date, "dddd").toUpperCase()
                                color: Theme.ink
                                font.family: Theme.font
                                font.pixelSize: 12
                                font.weight: Font.Bold
                            }

                            Caption {
                                text: Qt.formatDateTime(clock.date, "MMMM d, yyyy")
                            }
                        }
                    }
                }

                // ── weather ──────────────────────────────────────────────
                BrutalBox {
                    Layout.row: 1
                    Layout.column: 1
                    Layout.preferredWidth: 310
                    Layout.preferredHeight: 118

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        RowLayout {
                            spacing: 12

                            BrutalBox {
                                Layout.fillWidth: true
                                implicitHeight: 44
                                radius: 8
                                shadow: 3
                                fill: Theme.cream

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    spacing: 10

                                    Text {
                                        text: Weather.ready ? Weather.temp + "°C" : "--°C"
                                        color: Theme.ink
                                        font.family: Theme.font
                                        font.pixelSize: 22
                                        font.weight: Font.Bold
                                    }

                                    Rectangle {
                                        implicitWidth: 2
                                        implicitHeight: 22
                                        color: Theme.ink
                                        opacity: 0.25
                                    }

                                    Caption {
                                        Layout.fillWidth: true
                                        text: Weather.ready ? Weather.condition + " · " + Weather.place : "fetching weather…"
                                        color: Theme.ink
                                        font.pixelSize: 12
                                    }
                                }
                            }

                            BrutalBox {
                                implicitWidth: 44
                                implicitHeight: 44
                                radius: 8
                                shadow: 3
                                fill: Theme.cream

                                Glyph {
                                    anchors.centerIn: parent
                                    icon: Weather.icon
                                    interactive: false
                                    font.pixelSize: 20
                                }
                            }
                        }

                        BrutalBox {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 8
                            shadow: 3
                            fill: Theme.cream

                            Caption {
                                anchors.fill: parent
                                anchors.margins: 10
                                verticalAlignment: Text.AlignVCenter
                                text: "“ " + overlay.greeting()
                                color: Theme.ink
                                wrapMode: Text.Wrap
                                maximumLineCount: 2
                            }
                        }
                    }
                }

                // ── volume and mic ───────────────────────────────────────
                BrutalBox {
                    Layout.row: 0
                    Layout.column: 2
                    Layout.rowSpan: 2
                    Layout.preferredWidth: 110
                    Layout.fillHeight: true

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 14

                        Repeater {
                            model: [
                                {
                                    node: overlay.sink,
                                    tint: Theme.peach,
                                    icon: "",
                                    mutedIcon: ""
                                },
                                {
                                    node: overlay.source,
                                    tint: Theme.sage,
                                    icon: "",
                                    mutedIcon: ""
                                }
                            ]

                            ColumnLayout {
                                id: channel

                                required property var modelData
                                readonly property var audio: modelData.node?.audio ?? null

                                spacing: 10

                                IconButton {
                                    Layout.alignment: Qt.AlignHCenter
                                    icon: channel.audio?.muted ? channel.modelData.mutedIcon : channel.modelData.icon
                                    fill: channel.modelData.tint
                                    onClicked: if (channel.audio)
                                        channel.audio.muted = !channel.audio.muted
                                }

                                VSlider {
                                    Layout.alignment: Qt.AlignHCenter
                                    implicitHeight: 104
                                    value: channel.audio?.volume ?? 0
                                    tint: channel.audio?.muted ? Theme.cream : channel.modelData.tint
                                    onMoved: v => {
                                        if (channel.audio)
                                            channel.audio.volume = v;
                                    }
                                }

                                BrutalBox {
                                    Layout.alignment: Qt.AlignHCenter
                                    implicitWidth: 38
                                    implicitHeight: 20
                                    radius: 6
                                    shadow: 2
                                    fill: channel.modelData.tint

                                    Text {
                                        anchors.centerIn: parent
                                        text: Math.round((channel.audio?.volume ?? 0) * 100) + "%"
                                        color: Theme.ink
                                        font.family: Theme.font
                                        font.pixelSize: 10
                                        font.weight: Font.Bold
                                        font.italic: true
                                    }
                                }
                            }
                        }
                    }
                }

                // ── system specs ─────────────────────────────────────────
                BrutalBox {
                    Layout.row: 0
                    Layout.column: 3
                    Layout.rowSpan: 2
                    Layout.preferredWidth: 300
                    Layout.fillHeight: true

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        RowLayout {
                            spacing: 8

                            Glyph {
                                icon: ""
                                interactive: false
                                font.pixelSize: 13
                            }

                            Text {
                                text: "System Specs"
                                color: Theme.ink
                                font.family: Theme.font
                                font.pixelSize: 13
                                font.weight: Font.Bold
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 2
                            color: Theme.ink
                            opacity: 0.2
                        }

                        GridLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            columns: 2
                            rowSpacing: 10
                            columnSpacing: 10

                            Repeater {
                                model: [
                                    {
                                        label: "OS",
                                        value: "Arch Linux",
                                        icon: "",
                                        tint: Theme.butter
                                    },
                                    {
                                        label: "WM",
                                        value: Stats.wm,
                                        icon: "",
                                        tint: Theme.sky
                                    },
                                    {
                                        label: "Shell",
                                        value: "fish",
                                        icon: "",
                                        tint: Theme.sage
                                    },
                                    {
                                        label: "Host",
                                        value: Stats.host,
                                        icon: "",
                                        tint: Theme.salmon
                                    },
                                    {
                                        label: "Uptime",
                                        value: Stats.uptime,
                                        icon: "",
                                        tint: Theme.lavender
                                    },
                                    {
                                        label: "Packages",
                                        value: String(Stats.packages),
                                        icon: "",
                                        tint: Theme.rose
                                    }
                                ]

                                BrutalBox {
                                    id: spec

                                    required property var modelData

                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    radius: 8
                                    shadow: 2
                                    fill: Theme.cream

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 8
                                        anchors.rightMargin: 8
                                        spacing: 8

                                        BrutalBox {
                                            implicitWidth: 24
                                            implicitHeight: 24
                                            radius: 6
                                            shadow: 0
                                            fill: spec.modelData.tint

                                            Glyph {
                                                anchors.centerIn: parent
                                                icon: spec.modelData.icon
                                                interactive: false
                                                font.pixelSize: 11
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 0

                                            Caption {
                                                text: spec.modelData.label
                                                font.pixelSize: 9
                                            }

                                            Text {
                                                Layout.fillWidth: true
                                                text: spec.modelData.value
                                                color: Theme.ink
                                                font.family: Theme.font
                                                font.pixelSize: 11
                                                font.weight: Font.Bold
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // ── apps ─────────────────────────────────────────────────
                // the app buttons, edit the list below to swap them
                // icon is the icon theme name, glyph is the nerd font fallback and cmd is what runs
                BrutalBox {
                    Layout.row: 2
                    Layout.column: 0
                    Layout.rowSpan: 2
                    Layout.preferredWidth: 180
                    Layout.fillHeight: true

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10

                        Repeater {
                            model: [
                                {
                                    label: "Waterfox",
                                    icon: "waterfox",
                                    glyph: "",
                                    cmd: [Theme.bin("launch-browser")]
                                },
                                {
                                    label: "GitHub",
                                    icon: "github",
                                    glyph: "",
                                    cmd: [Theme.bin("launch-webapp"), "https://github.com"]
                                },
                                {
                                    label: "Discord",
                                    icon: "discord",
                                    glyph: "",
                                    cmd: ["discord"]
                                },
                                {
                                    label: "VS Code",
                                    icon: "vscode",
                                    glyph: "",
                                    cmd: ["code"]
                                },
                                {
                                    label: "Figma",
                                    icon: "figma-linux",
                                    glyph: "",
                                    cmd: ["gtk-launch", "figma-linux"] // its .desktop entry has the flags it needs (--no-sandbox)
                                },
                                {
                                    label: "Mail",
                                    icon: "thunderbird",
                                    glyph: "",
                                    cmd: ["thunderbird"]
                                }
                            ]

                            BrutalBox {
                                id: app

                                required property var modelData
                                readonly property string iconPath: Quickshell.iconPath(modelData.icon, true)

                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 8
                                shadow: 3
                                fill: Theme.cream
                                pressed: appArea.pressed

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    spacing: 10

                                    IconImage {
                                        visible: app.iconPath !== ""
                                        implicitSize: 18
                                        source: app.iconPath
                                    }

                                    Glyph {
                                        visible: app.iconPath === ""
                                        icon: app.modelData.glyph
                                        interactive: false
                                        font.pixelSize: 14
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: app.modelData.label
                                        color: Theme.ink
                                        font.family: Theme.font
                                        font.pixelSize: 12
                                        font.weight: Font.Bold
                                    }
                                }

                                MouseArea {
                                    id: appArea
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: overlay.run(app.modelData.cmd)
                                }
                            }
                        }
                    }
                }

                // ── now playing ──────────────────────────────────────────
                MediaCard {
                    Layout.row: 2
                    Layout.column: 1
                    Layout.columnSpan: 2
                    Layout.fillWidth: true
                    Layout.preferredHeight: 136
                }

                // ── cpu / ram / disk ─────────────────────────────────────
                BrutalBox {
                    Layout.row: 2
                    Layout.column: 3
                    Layout.preferredWidth: 300
                    Layout.preferredHeight: 136

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        Repeater {
                            model: [
                                {
                                    label: "CPU",
                                    key: "cpu",
                                    icon: "",
                                    tint: Theme.salmon
                                },
                                {
                                    label: "RAM",
                                    key: "mem",
                                    icon: "",
                                    tint: Theme.sky
                                },
                                {
                                    label: "Disk",
                                    key: "disk",
                                    icon: "",
                                    tint: Theme.sage
                                }
                            ]

                            BrutalBox {
                                id: meter

                                required property var modelData
                                // read here instead of in the model so a new reading doesnt rebuild the rows
                                                                // that used to restart every bar from zero
                                readonly property real value: modelData.key === "cpu" ? Stats.cpu : modelData.key === "mem" ? Stats.mem : Stats.disk

                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 8
                                shadow: 2
                                fill: Theme.cream

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 10
                                    spacing: 8

                                    BrutalBox {
                                        implicitWidth: 22
                                        implicitHeight: 22
                                        radius: 6
                                        shadow: 0
                                        fill: meter.modelData.tint

                                        Glyph {
                                            anchors.centerIn: parent
                                            icon: meter.modelData.icon
                                            interactive: false
                                            font.pixelSize: 10
                                        }
                                    }

                                    Text {
                                        Layout.preferredWidth: 34
                                        text: meter.modelData.label
                                        color: Theme.ink
                                        font.family: Theme.font
                                        font.pixelSize: 11
                                        font.weight: Font.Bold
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        implicitHeight: 12
                                        radius: 6
                                        color: Theme.paper
                                        border.width: 1.5
                                        border.color: Theme.ink

                                        Rectangle {
                                            x: 2
                                            y: 2
                                            height: parent.height - 4
                                            width: Math.max(0, (parent.width - 4) * Math.min(1, meter.value))
                                            radius: 4
                                            color: meter.modelData.tint

                                            Behavior on width {
                                                NumberAnimation {
                                                    duration: 600
                                                    easing.type: Easing.OutCubic
                                                }
                                            }
                                        }
                                    }

                                    Caption {
                                        Layout.preferredWidth: 32
                                        horizontalAlignment: Text.AlignRight
                                        text: Math.round(meter.value * 100) + "%"
                                        color: Theme.ink
                                    }
                                }
                            }
                        }
                    }
                }

                // ── quick links ──────────────────────────────────────────
                // edit the list below to change these, each one is a label, a nerd font icon,
                // a tint from Theme.qml and the url it opens as a web app
                // add or remove entries and the row resizes to fit
                BrutalBox {
                    Layout.row: 3
                    Layout.column: 1
                    Layout.columnSpan: 3
                    Layout.fillWidth: true
                    Layout.preferredHeight: 86

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12

                        Repeater {
                            model: [
                                {
                                    label: "GitHub",
                                    icon: "",
                                    tint: Theme.cream,
                                    url: "https://github.com"
                                },
                                {
                                    label: "Reddit",
                                    icon: "",
                                    tint: Theme.peach,
                                    url: "https://reddit.com"
                                },
                                {
                                    label: "YouTube",
                                    icon: "",
                                    tint: Theme.salmon,
                                    url: "https://youtube.com"
                                },
                                {
                                    label: "WhatsApp",
                                    icon: "",
                                    tint: Theme.sage,
                                    url: "https://web.whatsapp.com"
                                },
                                {
                                    label: "Gmail",
                                    icon: "",
                                    tint: Theme.rose,
                                    url: "https://mail.google.com"
                                },
                                {
                                    label: "Twitch",
                                    icon: "",
                                    tint: Theme.lavender,
                                    url: "https://twitch.tv"
                                }
                            ]

                            BrutalBox {
                                id: link

                                required property var modelData

                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 8
                                shadow: 3
                                fill: modelData.tint
                                pressed: linkArea.pressed

                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 4

                                    Glyph {
                                        Layout.alignment: Qt.AlignHCenter
                                        icon: link.modelData.icon
                                        interactive: false
                                        font.pixelSize: 18
                                    }

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: link.modelData.label
                                        color: Theme.ink
                                        font.family: Theme.font
                                        font.pixelSize: 10
                                        font.weight: Font.Bold
                                    }
                                }

                                MouseArea {
                                    id: linkArea
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: overlay.run([Theme.bin("launch-webapp"), link.modelData.url])
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
