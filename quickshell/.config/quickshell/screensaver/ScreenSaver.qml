import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs
import qs.components
import qs.services

// the screensaver, hypridle runs qs ipc call screensaver start after a while and stop when youre back
// pastel cards drift and bounce over a dot grid with faint falling lambdas behind them
// symbol cards, lambda calculus terms, a desk calendar, the weather, live stats (and battery on laptops),
// one of your open tasks, whats playing and a slow wandering clock
// the cards share one space across every screen so they drift from one monitor onto the next
// they squish into their shadows at the edges and any key or mouse movement dismisses it
Scope {
    id: root

    property bool active: false
    property string task: "" // a random open task from the desktop widget for the sticky note

    // each cards motion lives in a Body, drawn on every screen by a Card
    Body { id: tile0 }
    Body { id: tile1 }
    Body { id: tile2 }
    Body { id: tile3 }
    Body { id: tile4 }
    Body { id: term0; speed: 45 }
    Body { id: term1; speed: 45 }
    Body { id: term2; speed: 45 }
    Body { id: cpuCard; speed: 42 }
    Body { id: memCard; speed: 42 }
    Body { id: diskCard; speed: 42 }
    Body { id: batteryCard; speed: 42 }
    Body { id: calendarCard; speed: 40 }
    Body { id: weatherCard; speed: 50 }
    Body { id: noteCard; speed: 35 }
    Body { id: mediaCard; speed: 38 }
    Body { id: clockCard; speed: 28 }

    readonly property var tileBodies: [tile0, tile1, tile2, tile3, tile4]
    readonly property var termBodies: [term0, term1, term2]
    readonly property var bodies: tileBodies.concat(termBodies, [cpuCard, memCard, diskCard, batteryCard, calendarCard, weatherCard, noteCard, mediaCard, clockCard])

    // the box around every screen in the compositors layout (logical pixels)
    readonly property rect bounds: {
        let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
        for (const sc of Quickshell.screens) {
            x0 = Math.min(x0, sc.x);
            y0 = Math.min(y0, sc.y);
            x1 = Math.max(x1, sc.x + sc.width);
            y1 = Math.max(y1, sc.y + sc.height);
        }
        return x0 === Infinity ? Qt.rect(0, 0, 0, 0) : Qt.rect(x0, y0, x1 - x0, y1 - y0);
    }
    property real time: 0 // seconds of animation for the rocking
    property var terms: [] // the lambda terms on show, picked fresh each time
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? null

    // every card starts somewhere random heading somewhere random
    function scatter(): void {
        for (const b of bodies) {
            b.x = Math.random() * Math.max(0, bounds.width - b.w - b.shadow);
            b.y = Math.random() * Math.max(0, bounds.height - b.h - b.shadow);
            b.vx = (Math.random() < 0.5 ? -1 : 1) * b.speed * (0.6 + Math.random() * 0.4);
            b.vy = (Math.random() < 0.5 ? -1 : 1) * b.speed * (0.6 + Math.random() * 0.4);
        }
    }

    // move every card along and bounce off the edges of the whole space
    function step(frameTime: real): void {
        const dt = Math.min(frameTime, 0.05);
        time += dt;
        for (const b of bodies) {
            const maxX = bounds.width - b.w - b.shadow;
            const maxY = bounds.height - b.h - b.shadow;
            let nx = b.x + b.vx * dt;
            let ny = b.y + b.vy * dt;
            if (nx < 0 || nx > maxX) {
                b.vx = -b.vx;
                nx = Math.max(0, Math.min(maxX, nx));
                b.squishUntil = time + 0.14;
            }
            if (ny < 0 || ny > maxY) {
                b.vy = -b.vy;
                ny = Math.max(0, Math.min(maxY, ny));
                b.squishUntil = time + 0.14;
            }
            b.x = nx;
            b.y = ny;
            b.angle = b.rock * Math.sin(time * 2 * Math.PI / b.period + b.phase);
            b.squished = time < b.squishUntil;
        }
    }

    IpcHandler {
        target: "screensaver"

        function start(): void {
            Ui.closeMenus();
            taskRead.running = true;
            root.terms = root.pickTerms();
            root.scatter();
            root.active = true;
        }

        function stop(): void {
            root.active = false;
        }
    }

    Process {
        id: taskRead
        command: ["cat", Quickshell.env("HOME") + "/.local/state/neo/tasks.json"]
        stdout: StdioCollector {
            id: taskOut
            onStreamFinished: {
                let open = [];
                try {
                    open = JSON.parse(taskOut.text).filter(t => !t.done);
                } catch (e) {}
                root.task = open.length ? open[Math.floor(Math.random() * open.length)].text : "";
            }
        }
    }

    // famous lambda terms, each screen shows 2 or 3 picked fresh every time
    readonly property var lambdaTerms: [
        { expr: "λx.x", name: "identity" },
        { expr: "λx.λy.x", name: "true · K" },
        { expr: "λx.λy.y", name: "false" },
        { expr: "λf.λx.x", name: "zero" },
        { expr: "λf.λx.f (f x)", name: "two" },
        { expr: "λn.λf.λx.f (n f x)", name: "successor" },
        { expr: "λm.λn.λf.λx.m f (n f x)", name: "plus" },
        { expr: "λm.λn.λf.m (n f)", name: "times" },
        { expr: "λp.λq.p q p", name: "and" },
        { expr: "λp.λq.p p q", name: "or" },
        { expr: "λp.λa.λb.p b a", name: "not" },
        { expr: "λx.λy.λf.f x y", name: "pair" },
        { expr: "λx.λy.λz.x z (y z)", name: "S combinator" },
        { expr: "λf.λg.λx.f (g x)", name: "compose · B" },
        { expr: "λf.λx.λy.f y x", name: "flip · C" },
        { expr: "λx.x x", name: "self-application · ω" },
        { expr: "(λx.x x) (λx.x x)", name: "omega · Ω" },
        { expr: "λf.(λx.f (x x)) (λx.f (x x))", name: "Y combinator" }
    ]

    function pickTerms(): var {
        const pool = lambdaTerms.slice();
        for (let i = pool.length - 1; i > 0; i--) {
            const j = Math.floor(Math.random() * (i + 1));
            [pool[i], pool[j]] = [pool[j], pool[i]];
        }
        return pool.slice(0, 2 + Math.floor(Math.random() * 2));
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Binding {
        target: Ui
        property: "screensaverOn"
        value: root.active
    }

    LazyLoader {
        active: root.active

        Variants {
            model: Quickshell.screens

            PanelWindow {
                id: win

                required property var modelData
                // the window appearing under the pointer counts as movement so ignore it briefly
                property bool armed: false

                screen: modelData
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                exclusionMode: ExclusionMode.Ignore
                color: "transparent"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
                WlrLayershell.namespace: "neo-screensaver"

                Timer {
                    interval: 800
                    running: true
                    onTriggered: win.armed = true
                }

                // one screen moves the cards and the others just draw them where they are
                FrameAnimation {
                    running: win.modelData === Quickshell.screens[0]
                    onTriggered: root.step(frameTime)
                }

                Item {
                    id: scene

                    anchors.fill: parent
                    opacity: 0
                    Component.onCompleted: opacity = 1

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 700
                            easing.type: Easing.OutCubic
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        color: Theme.cream
                    }

                    // faint dot grid like graph paper
                    Canvas {
                        anchors.fill: parent
                        onPaint: {
                            const ctx = getContext("2d");
                            ctx.fillStyle = Qt.rgba(0.106, 0.102, 0.098, 0.13);
                            // in desktop coords so the grid runs on unbroken across screens
                            const ox = ((14 - win.modelData.x) % 28 + 28) % 28;
                            const oy = ((14 - win.modelData.y) % 28 + 28) % 28;
                            for (let x = ox; x < width; x += 28)
                                for (let y = oy; y < height; y += 28)
                                    ctx.fillRect(x - 1, y - 1, 2, 2);
                        }
                    }

                    // faint lambdas and marks falling behind everything, a nod to cmatrix
                    Item {
                        anchors.fill: parent

                        Repeater {
                            id: drops
                            model: 40

                            Text {
                                required property int index
                                property real speed: 25 + Math.random() * 55

                                x: Math.random() * win.width
                                y: Math.random() * win.height
                                text: ["λ", "λ.", "·", "+", "*", "°"][index % 6]
                                color: index % 3 === 0 ? Theme.accent : Theme.muted
                                opacity: 0.2 + Math.random() * 0.3
                                font.family: Theme.font
                                font.pixelSize: 14 + Math.random() * 20
                                font.italic: true
                            }
                        }

                        FrameAnimation {
                            running: true
                            onTriggered: {
                                const dt = Math.min(frameTime, 0.05);
                                for (let i = 0; i < drops.count; i++) {
                                    const d = drops.itemAt(i);
                                    d.y += d.speed * dt;
                                    if (d.y > win.height) {
                                        d.y = -40;
                                        d.x = Math.random() * win.width;
                                    }
                                }
                            }
                        }
                    }

                    // the shared space, placed so this screen shows its own part
                    Item {
                        x: root.bounds.x - win.modelData.x
                        y: root.bounds.y - win.modelData.y
                        width: root.bounds.width
                        height: root.bounds.height

                        Repeater {
                            model: [
                                { w: 150, h: 150, round: false, tint: Theme.lavender, text: "λ", icon: false },
                                { w: 120, h: 120, round: true, tint: Theme.sky, text: "", icon: true },
                                { w: 170, h: 110, round: false, tint: Theme.sage, text: "", icon: true },
                                { w: 110, h: 110, round: false, tint: Theme.butter, text: "", icon: true },
                                { w: 130, h: 130, round: true, tint: Theme.salmon, text: "", icon: true }
                            ]

                            Card {
                                body: root.tileBodies[index]
                                id: tile

                                required property var modelData
                                required property int index

                                width: modelData.w
                                height: modelData.h
                                radius: modelData.round ? width / 2 : 14
                                fill: modelData.tint

                                Text {
                                    anchors.centerIn: parent
                                    text: tile.modelData.text
                                    color: Theme.ink
                                    font.family: tile.modelData.icon ? Theme.iconFont : Theme.font
                                    font.pixelSize: tile.modelData.icon ? 46 : 64
                                    font.weight: Font.Bold
                                    font.italic: !tile.modelData.icon
                                }
                            }
                        }

                        // lambda calculus written out on paper cards, 2 or 3 picked at random
                        Repeater {
                            model: root.terms

                            Card {
                                body: root.termBodies[index]
                                id: term

                                required property var modelData
                                required property int index

                                width: termText.implicitWidth + 40
                                height: termText.implicitHeight + termName.implicitHeight + 30
                                radius: 10
                                shadow: 3
                                fill: Theme.paper

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 2

                                    Text {
                                        id: termText
                                        text: term.modelData.expr
                                        color: Theme.ink
                                        font.family: Theme.font
                                        font.pixelSize: 20
                                        font.weight: Font.Bold
                                    }

                                    Text {
                                        id: termName
                                        text: term.modelData.name
                                        color: Qt.darker(Theme.accent, 1.6)
                                        font.family: Theme.font
                                        font.pixelSize: 12
                                        font.italic: true
                                    }
                                }
                            }
                        }

                        // live system stats each on their own card, plus the battery on laptops
                        Card {
                            body: cpuCard
                            width: 172
                            height: 96
                            radius: 12
                            fill: Theme.salmon

                            GaugeFace {
                                label: "cpu"
                                icon: ""
                                value: Stats.cpu
                            }
                        }

                        Card {
                            body: memCard
                            width: 172
                            height: 96
                            radius: 12
                            fill: Theme.sky

                            GaugeFace {
                                label: "memory"
                                icon: ""
                                value: Stats.mem
                            }
                        }

                        Card {
                            body: diskCard
                            width: 172
                            height: 96
                            radius: 12
                            fill: Theme.sage

                            GaugeFace {
                                label: "disk"
                                icon: ""
                                value: Stats.disk
                            }
                        }

                        Card {
                            body: batteryCard
                            id: battery

                            readonly property var bat: UPower.displayDevice

                            visible: bat?.isLaptopBattery ?? false
                            width: 172
                            height: 96
                            radius: 12
                            fill: Theme.peach

                            GaugeFace {
                                label: UPower.onBattery ? "battery" : "charging"
                                icon: !UPower.onBattery ? "" : value > 0.6 ? "" : value > 0.3 ? "" : ""
                                value: battery.bat?.percentage ?? 0
                            }
                        }

                        // a desk calendar for today
                        Card {
                            body: calendarCard
                            width: 132
                            height: 156
                            radius: 12
                            fill: Theme.paper

                            Column {
                                anchors.centerIn: parent
                                spacing: 2

                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: monthText.implicitWidth + 18
                                    height: monthText.implicitHeight + 6
                                    radius: 6
                                    color: Theme.salmon
                                    border.width: Theme.border
                                    border.color: Theme.ink

                                    Text {
                                        id: monthText
                                        anchors.centerIn: parent
                                        text: Qt.formatDateTime(clock.date, "MMM").toUpperCase()
                                        color: Theme.ink
                                        font.family: Theme.font
                                        font.pixelSize: 14
                                        font.weight: Font.Bold
                                    }
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Qt.formatDateTime(clock.date, "d")
                                    color: Theme.ink
                                    font.family: Theme.font
                                    font.pixelSize: 58
                                    font.weight: Font.Bold
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Qt.formatDateTime(clock.date, "dddd").toLowerCase()
                                    color: Theme.ink
                                    font.family: Theme.font
                                    font.pixelSize: 13
                                    font.italic: true
                                }
                            }
                        }

                        // the weather outside
                        Card {
                            body: weatherCard
                            visible: Weather.ready
                            width: weatherRow.implicitWidth + 40
                            height: 96
                            radius: 14
                            fill: Theme.sky

                            Row {
                                id: weatherRow
                                anchors.centerIn: parent
                                spacing: 12

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: Weather.icon
                                    color: Theme.ink
                                    font.family: Theme.iconFont
                                    font.pixelSize: 38
                                }

                                Column {
                                    anchors.verticalCenter: parent.verticalCenter

                                    Text {
                                        text: Weather.temp + "°"
                                        color: Theme.ink
                                        font.family: Theme.font
                                        font.pixelSize: 30
                                        font.weight: Font.Bold
                                    }

                                    Text {
                                        text: Weather.condition.toLowerCase()
                                        color: Theme.ink
                                        font.family: Theme.font
                                        font.pixelSize: 12
                                        font.italic: true
                                    }
                                }
                            }
                        }

                        // a sticky note with one of your open tasks
                        Card {
                            body: noteCard
                            visible: root.task !== ""
                            width: 240
                            height: noteText.implicitHeight + 64
                            radius: 4
                            fill: Theme.butter

                            Column {
                                anchors.fill: parent
                                anchors.margins: 16
                                spacing: 6

                                Text {
                                    text: "to do"
                                    color: Theme.ink
                                    font.family: Theme.font
                                    font.pixelSize: 12
                                    font.italic: true
                                }

                                Text {
                                    id: noteText
                                    width: parent.width
                                    text: root.task
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 4
                                    elide: Text.ElideRight
                                    color: Theme.ink
                                    font.family: Theme.font
                                    font.pixelSize: 16
                                    font.weight: Font.Bold
                                }
                            }
                        }

                        // whats playing with the album art
                        Card {
                            body: mediaCard
                            visible: root.player !== null
                            width: 340
                            height: 96
                            radius: 14
                            fill: Theme.lavender

                            Row {
                                anchors.fill: parent
                                anchors.margins: 14
                                spacing: 12

                                Rectangle {
                                    width: 64
                                    height: 64
                                    radius: 8
                                    color: Theme.paper
                                    border.width: Theme.border
                                    border.color: Theme.ink
                                    clip: true

                                    Image {
                                        anchors.fill: parent
                                        anchors.margins: Theme.border
                                        source: root.player?.trackArtUrl ?? ""
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                    }
                                }

                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 76
                                    spacing: 2

                                    Text {
                                        width: parent.width
                                        text: root.player?.trackTitle ?? ""
                                        elide: Text.ElideRight
                                        color: Theme.ink
                                        font.family: Theme.font
                                        font.pixelSize: 16
                                        font.weight: Font.Bold
                                    }

                                    Text {
                                        width: parent.width
                                        text: root.player?.trackArtist ?? ""
                                        elide: Text.ElideRight
                                        color: Theme.ink
                                        font.family: Theme.font
                                        font.pixelSize: 13
                                        font.italic: true
                                    }
                                }
                            }
                        }

                        // the clock wanders slower than the cards and stays on top
                        Card {
                            body: clockCard
                            z: 10
                            width: 440
                            height: face.implicitHeight + 44
                            radius: 16
                            shadow: 6
                            fill: Theme.paper

                            ColumnLayout {
                                id: face

                                anchors.centerIn: parent
                                spacing: 4

                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: Qt.formatDateTime(clock.date, "HH:mm")
                                    color: Theme.ink
                                    font.family: Theme.font
                                    font.pixelSize: 96
                                    font.weight: Font.Bold
                                }

                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: Qt.formatDateTime(clock.date, "dddd d MMMM").toLowerCase()
                                    color: Theme.ink
                                    font.family: Theme.font
                                    font.pixelSize: 20
                                    font.italic: true
                                }
                            }
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.BlankCursor
                    onPositionChanged: if (win.armed)
                        root.active = false
                    onPressed: root.active = false
                }

                Item {
                    focus: true
                    Component.onCompleted: forceActiveFocus()
                    Keys.onPressed: event => {
                        root.active = false;
                        event.accepted = true;
                    }
                }
            }
        }
    }
}
