import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs
import qs.components

// one search window with a few modes (Ui.launcherMode)
//   apps       super space    enter launches the app
//   clipboard  super ctrl v   enter copies the entry back to the clipboard
//   keys       super k        every bind that has a description
//   emoji      super ctrl e   enter copies the emoji
// apps keys and emoji stay empty until you type, clipboard shows recent stuff straight away
// up down or tab move and esc closes, its built fresh every time it opens
LazyLoader {
    active: Ui.launcherOpen

    Overlay {
        id: overlay

        readonly property string mode: Ui.launcherMode
        readonly property bool typeFirst: mode !== "clipboard"
        readonly property int rowHeight: 44
        readonly property int visibleRows: 8
        property string query: ""
        property var clips: []
        property var keybinds: []
        property var emojis: []

        readonly property string placeholder: ({
                apps: "search apps",
                clipboard: "search clipboard history",
                keys: "search keybinds",
                emoji: "search emoji"
            })[mode]
        readonly property string modeIcon: ({
                apps: "",
                clipboard: "",
                keys: "",
                emoji: "\uf118"
            })[mode]

        // each row is { kind, title, detail, icon?, app?, line? }
        readonly property var results: {
            const q = query.trim().toLowerCase();
            if (typeFirst && q === "")
                return [];
            if (mode === "apps")
                return rankApps(DesktopEntries.applications.values.filter(a => !a.noDisplay).map(a => ({
                                kind: "app",
                                title: a.name.toLowerCase(),
                                detail: (a.genericName ?? "").toLowerCase(),
                                keywords: (a.keywords ?? []).map(k => k.toLowerCase()),
                                comment: (a.comment ?? "").toLowerCase(),
                                symbol: appSymbol(a),
                                app: a
                            })), q);
            if (mode === "keys")
                return rank(keybinds, q);
            if (mode === "emoji")
                return rank(emojis, q).slice(0, 60);
            // clipboard is newest first with a plain substring match since fuzzy is too loose for long text
            return q === "" ? clips : clips.filter(c => c.title.toLowerCase().includes(q));
        }

        // best score first, ties in natural order so workspace 2 comes before workspace 10
        function rank(rows: var, q: string): var {
            const natural = t => t.toLowerCase().replace(/\d+/g, n => n.padStart(4, "0"));
            return rows.map(r => ({
                        r: r,
                        s: score(r.title, r.extra ?? r.detail, q)
                    })).filter(x => x.s > 0).sort((a, b) => b.s - a.s || natural(a.r.title).localeCompare(natural(b.r.title))).map(x => x.r);
        }

        // apps match on the name first (whole, start, start of a word, anywhere, initials, then all but
                // the last letter so files still finds superfile), then keywords or the kind of app,
                // then the description, then letters in order. ties go to the shorter name
        function rankApps(rows: var, q: string): var {
            return rows.map(r => ({
                        r: r,
                        s: appScore(r, q)
                    })).filter(x => x.s > 0).sort((a, b) => b.s - a.s || a.r.title.length - b.r.title.length || a.r.title.localeCompare(b.r.title)).map(x => x.r);
        }

        function appScore(r: var, q: string): int {
            const n = r.title;
            const wordStart = t => t.split(/[\s\-_.;,]+/).some(w => w.startsWith(q));
            if (n === q)
                return 1000;
            if (n.startsWith(q))
                return 900;
            if (wordStart(n))
                return 800;
            if (n.includes(q))
                return 700 - n.indexOf(q);
            if (q.length >= 2 && n.split(/[\s\-_.]+/).map(w => w.charAt(0)).join("").startsWith(q))
                return 650;
            if (q.length >= 5 && n.includes(q.slice(0, -1)))
                return 600;
            if (r.keywords.some(k => k === q))
                return 550;
            if (r.detail.startsWith(q))
                return 520;
            if (r.keywords.some(k => k.startsWith(q)))
                return 500;
            if (r.keywords.some(k => k.includes(q)))
                return 450;
            if (wordStart(r.detail))
                return 400;
            if (r.detail.includes(q))
                return 350;
            if (wordStart(r.comment))
                return 250;
            if (r.comment.includes(q))
                return 200;
            // letters in order and close together
            let i = 0, first = -1, last = -1;
            for (let j = 0; j < n.length && i < q.length; j++)
                if (n[j] === q[i]) {
                    if (i === 0)
                        first = j;
                    last = j;
                    i++;
                }
            return i === q.length && last - first < q.length + 3 ? 100 : 0;
        }

        // every app gets an ink nerd font symbol on a sand tile so the list looks even
                // one for the app if theres a match, otherwise its category, otherwise its first letter
        readonly property var appSymbols: [
            [/waterfox|firefox|librewolf|zen-browser/, 0xF0239],
            [/chromium|chrome|brave/, 0xF02AF],
            [/vscode|visual studio|codium|zed/, 0xF0A1E],
            [/discord|vesktop/, 0xF066F],
            [/spotify/, 0xF04C7],
            [/signal|telegram|whatsapp|element/, 0xF0B79],
            [/thunderbird|email|mail/, 0xF01EE],
            [/obsidian/, 0xF01C8],
            [/claude/, 0xF0AE2],
            [/kitty|terminal|alacritty|foot|ghostty/, 0xF018D],
            [/neovim|nvim|vim/, 0xE62B],
            [/superfile|file manager|nautilus|thunar|yazi/, 0xF024B],
            [/calculator/, 0xF00EC],
            [/zathura|pdf|evince|papers|okular/, 0xF0226],
            [/imv|image viewer|loupe|eog/, 0xF02E9],
            [/gimp|krita|inkscape|satty|drawing/, 0xF03D8],
            [/figma|vector/, 0xF0560],
            [/steam|lutris|heroic/, 0xF04D3],
            [/wine/, 0xF0876],
            [/btop|htop|system monitor/, 0xF029A],
            [/lstopo|hardware/, 0xF061A],
            [/java|jshell|jconsole/, 0xF0B37],
            [/localsend|share/, 0xF0497],
            [/scrcpy|android/, 0xF011C],
            [/solaar|mouse/, 0xF037D],
            [/v4l2|webcam|camera|vidcap/, 0xF05A0],
            [/mpv|vlc|video|celluloid/, 0xF0567],
            [/wiremix|pavucontrol|volume|mixer/, 0xF057E],
            [/cliamp|music|audio/, 0xF075A],
            [/docker/, 0xF0868],
            [/snapper|restore|backup|timeshift/, 0xF006F],
            [/qt6ct|settings|preferences|config/, 0xF0493]
        ]
        readonly property var categorySymbols: [
            ["WebBrowser", 0xF059F],
            ["InstantMessaging", 0xF0B79],
            ["Email", 0xF01EE],
            ["TerminalEmulator", 0xF018D],
            ["Development", 0xF0169],
            ["Graphics", 0xF02E9],
            ["Video", 0xF0567],
            ["Audio", 0xF075A],
            ["Game", 0xF0297],
            ["Office", 0xF0219],
            ["Education", 0xF0474],
            ["Settings", 0xF0493],
            ["System", 0xF0493],
            ["Utility", 0xF1064]
        ]

        function appSymbol(a: var): string {
            const about = [a.id, a.name, a.genericName, a.icon].join(" ").toLowerCase();
            for (const [match, code] of appSymbols)
                if (match.test(about))
                    return String.fromCodePoint(code);
            const cats = a.categories ?? [];
            for (const [cat, code] of categorySymbols)
                if (cats.includes(cat))
                    return String.fromCodePoint(code);
            return "";
        }

        // title prefix beats word prefix beats substring beats the extra text, then letters in order (vsc)
        function score(title: string, extra: string, q: string): int {
            const t = title.toLowerCase();
            if (t.startsWith(q))
                return 100;
            if (t.split(/[\s\-_.]+/).some(w => w.startsWith(q)))
                return 70;
            if (t.includes(q))
                return 50;
            if ((extra || "").toLowerCase().includes(q))
                return 25;
            let i = 0;
            for (const c of t)
                if (c === q[i])
                    i++;
            return i === q.length ? 10 : 0;
        }

        // builds SUPER SHIFT ` from hyprctls modmask bits and key names
        function keyLabel(b: var): string {
            const mods = [[64, "SUPER"], [4, "CTRL"], [8, "ALT"], [1, "SHIFT"]].filter(m => b.modmask & m[0]).map(m => m[1]);
            const names = {
                "code:10": "1",
                "code:11": "2",
                "code:12": "3",
                "code:13": "4",
                "code:14": "5",
                "code:15": "6",
                "code:16": "7",
                "code:17": "8",
                "code:18": "9",
                "code:19": "0",
                "code:20": "-",
                "code:21": "=",
                "code:61": "/",
                "mouse:272": "LMB",
                "mouse:273": "RMB",
                "mouse_down": "SCROLL ↓",
                "mouse_up": "SCROLL ↑",
                "grave": "`",
                "comma": ",",
                "slash": "/"
            };
            // keycode binds (code:10 etc) come through with an empty key and the number in keycode
            const raw = b.key !== "" ? b.key : "code:" + b.keycode;
            const key = names[raw.toLowerCase()] ?? raw.toUpperCase();
            return mods.concat([key]).join(" ");
        }

        function activate(i: int): void {
            const r = results[i];
            if (!r)
                return;
            if (r.kind === "app") {
                if (r.app.runInTerminal)
                    Quickshell.execDetached(["kitty", "-e"].concat(r.app.command));
                else
                    r.app.execute();
            } else if (r.kind === "emoji") {
                Quickshell.execDetached(["wl-copy", r.glyph]);
            } else if (r.kind === "clip") {
                Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "sh", r.line]);
            }
            Ui.launcherOpen = false;
        }

        onDismissed: Ui.launcherOpen = false

        Process {
            running: overlay.mode === "clipboard"
            command: ["cliphist", "list"]
            stdout: StdioCollector {
                id: clipOut
                onStreamFinished: overlay.clips = clipOut.text.split("\n").filter(l => l !== "").slice(0, 300).map(l => ({
                            kind: "clip",
                            title: l.slice(l.indexOf("\t") + 1).replace(/\s+/g, " ").trim(),
                            detail: "",
                            line: l
                        }))
            }
        }

        Process {
            running: overlay.mode === "emoji"
            command: ["cat", Quickshell.shellDir + "/launcher/emoji.txt"]
            stdout: StdioCollector {
                id: emojiOut
                onStreamFinished: overlay.emojis = emojiOut.text.split("\n").filter(l => l !== "").map(l => {
                    const [glyph, name] = l.split("\t");
                    return {
                        kind: "emoji",
                        title: name,
                        detail: "",
                        glyph: glyph
                    };
                })
            }
        }

        Process {
            running: overlay.mode === "keys"
            command: ["hyprctl", "binds", "-j"]
            stdout: StdioCollector {
                id: keysOut
                onStreamFinished: {
                    try {
                        overlay.keybinds = JSON.parse(keysOut.text).filter(b => b.has_description).map(b => ({
                                    kind: "key",
                                    title: b.description,
                                    detail: overlay.keyLabel(b)
                                }));
                    } catch (e) {
                        overlay.keybinds = [];
                    }
                }
            }
        }

        // pinned near the top so the card grows down as results come in
        BrutalBox {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(parent.height * 0.22)
            width: 600
            height: content.implicitHeight + 28
            fill: Theme.cream

            // stops clicks on the card reaching the backdrop
            MouseArea {
                anchors.fill: parent
            }

            ColumnLayout {
                id: content

                anchors.fill: parent
                anchors.margins: 14
                spacing: 12

                BrutalBox {
                    Layout.fillWidth: true
                    Layout.rightMargin: 2
                    implicitHeight: 44
                    radius: 8
                    shadow: 2
                    fill: Theme.paper

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        spacing: 10

                        Glyph {
                            icon: overlay.modeIcon
                            interactive: false
                            font.pixelSize: 14
                        }

                        TextInput {
                            id: input

                            Layout.fillWidth: true
                            color: Theme.ink
                            font.family: Theme.font
                            font.pixelSize: 15
                            selectionColor: Theme.accent
                            selectedTextColor: Theme.ink
                            clip: true
                            focus: true
                            Component.onCompleted: {
                                text = Ui.launcherQuery;
                                Ui.launcherQuery = "";
                                forceActiveFocus();
                            }
                            onTextChanged: {
                                overlay.query = text;
                                list.currentIndex = 0;
                            }
                            Keys.onEscapePressed: Ui.launcherOpen = false
                            Keys.onDownPressed: list.incrementCurrentIndex()
                            Keys.onTabPressed: list.incrementCurrentIndex()
                            Keys.onUpPressed: list.decrementCurrentIndex()
                            Keys.onBacktabPressed: list.decrementCurrentIndex()
                            Keys.onReturnPressed: overlay.activate(list.currentIndex)
                            Keys.onEnterPressed: overlay.activate(list.currentIndex)

                            Text {
                                visible: input.text === ""
                                text: overlay.placeholder
                                color: Theme.muted
                                font.family: Theme.font
                                font.pixelSize: 15
                                font.italic: true
                            }
                        }
                    }
                }

                ListView {
                    id: list

                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(count, overlay.visibleRows) * overlay.rowHeight
                    visible: count > 0
                    clip: true
                    model: overlay.results
                    keyNavigationWraps: true
                    boundsBehavior: Flickable.StopAtBounds
                    highlightMoveDuration: 0

                    delegate: Item {
                        id: row

                        required property var modelData
                        required property int index
                        readonly property bool current: ListView.isCurrentItem

                        width: list.width
                        height: overlay.rowHeight

                        BrutalBox {
                            y: 2
                            width: parent.width - 4
                            height: parent.height - 6
                            radius: 8
                            shadow: 2
                            flat: !row.current
                            fill: Theme.accent

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 12
                                spacing: 12

                                // the apps symbol in ink on a sand tile, or its first letter if it has none
                                Rectangle {
                                    visible: row.modelData.kind === "app"
                                    implicitWidth: 24
                                    implicitHeight: 24
                                    radius: 6
                                    color: Theme.sand
                                    border.width: 1.5
                                    border.color: Theme.ink

                                    Text {
                                        anchors.centerIn: parent
                                        text: row.modelData.symbol || row.modelData.title.charAt(0)
                                        color: Theme.ink
                                        font.family: row.modelData.symbol ? Theme.iconFont : Theme.font
                                        font.pixelSize: row.modelData.symbol ? 14 : 12
                                        font.weight: Font.Bold
                                    }
                                }

                                Text {
                                    visible: row.modelData.kind === "emoji"
                                    text: row.modelData.glyph ?? ""
                                    font.family: "Noto Color Emoji"
                                    font.pixelSize: 18
                                }

                                Glyph {
                                    visible: row.modelData.kind === "clip"
                                    icon: row.modelData.title.startsWith("[[ binary data") ? "" : ""
                                    interactive: false
                                    font.pixelSize: 13
                                    color: row.current ? Theme.ink : Theme.muted
                                }

                                Text {
                                    text: row.modelData.title
                                    color: Theme.ink
                                    font.family: Theme.font
                                    font.pixelSize: 13
                                    font.weight: row.modelData.kind === "clip" ? Font.Normal : Font.Bold
                                    elide: Text.ElideRight
                                    Layout.fillWidth: row.modelData.kind === "clip"
                                    Layout.maximumWidth: row.modelData.kind === "clip" ? Number.POSITIVE_INFINITY : 320
                                }

                                Text {
                                    visible: row.modelData.kind === "app"
                                    text: row.modelData.detail ?? ""
                                    color: row.current ? Theme.ink : Theme.muted
                                    font.family: Theme.font
                                    font.pixelSize: 11
                                    font.italic: true
                                    elide: Text.ElideRight
                                    horizontalAlignment: Text.AlignRight
                                    Layout.fillWidth: true
                                }

                                // the key combo as a little outlined keycap
                                Item {
                                    visible: row.modelData.kind === "key"
                                    Layout.fillWidth: true
                                    implicitHeight: 22

                                    Rectangle {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: keyText.implicitWidth + 12
                                        height: 22
                                        radius: 5
                                        color: Theme.paper
                                        border.width: 1.5
                                        border.color: Theme.ink

                                        Text {
                                            id: keyText
                                            anchors.centerIn: parent
                                            text: row.modelData.detail ?? ""
                                            color: Theme.ink
                                            font.family: Theme.font
                                            font.pixelSize: 11
                                            font.weight: Font.Bold
                                        }
                                    }
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: list.currentIndex = row.index
                            onClicked: overlay.activate(row.index)
                        }
                    }
                }

                Text {
                    visible: list.count === 0 && overlay.query.trim() !== ""
                    text: "Nothing matches “" + overlay.query.trim() + "”"
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: 13
                    font.italic: true
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 4
                    Layout.bottomMargin: 6
                }

                Text {
                    visible: overlay.mode === "clipboard" && overlay.clips.length === 0
                    text: "Clipboard history is empty"
                    color: Theme.muted
                    font.family: Theme.font
                    font.pixelSize: 13
                    font.italic: true
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 4
                    Layout.bottomMargin: 6
                }
            }
        }
    }
}
