import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import "Engine.js" as Engine

// scientific calculator in its own window
// open it with the calculator key, Calculator in the launcher or qs ipc call calc toggle
// type a sum (the keys type too) and enter works it out
// hex (0x1F or $1F), binary (0b101) and octal (0o17) work anywhere and whole answers show in all three
// the syntax lives in Engine.js, esc clears then closes and up down recall old sums
Scope {
    id: root

    // kept out here so they survive closing the window
    property var history: [] // [{ expr, result }] newest first
    property real ans: 0
    property bool degrees: true
    property bool programmer: false // the left keys, either scientific or hex digits and bitwise

    readonly property var sciKeys: [
        { label: "sin", text: "sin(" }, { label: "cos", text: "cos(" }, { label: "tan", text: "tan(" },
        { label: "asin", text: "asin(" }, { label: "acos", text: "acos(" }, { label: "atan", text: "atan(" },
        { label: "ln", text: "ln(" }, { label: "log", text: "log(" }, { label: "√", text: "√" },
        { label: "xʸ", text: "^" }, { label: "n!", text: "!" }, { label: "mod", text: " mod " },
        { label: "π", text: "π" }, { label: "e", text: "e" }, { label: "ans", text: "ans" }
    ]
    readonly property var progKeys: [
        { label: "A", text: "A" }, { label: "B", text: "B" }, { label: "C", text: "C" },
        { label: "D", text: "D" }, { label: "E", text: "E" }, { label: "F", text: "F" },
        { label: "and", text: " & " }, { label: "or", text: " | " }, { label: "xor", text: " xor " },
        { label: "<<", text: " << " }, { label: ">>", text: " >> " }, { label: "not", text: "~" },
        { label: "0x", text: "0x" }, { label: "0b", text: "0b" }, { label: "0o", text: "0o" }
    ]
    readonly property var numKeys: [
        { label: "AC", action: "clear", tint: Theme.salmon }, { label: "(", text: "(" }, { label: ")", text: ")" }, { label: "÷", text: "÷", op: true },
        { label: "7", text: "7" }, { label: "8", text: "8" }, { label: "9", text: "9" }, { label: "×", text: "×", op: true },
        { label: "4", text: "4" }, { label: "5", text: "5" }, { label: "6", text: "6" }, { label: "−", text: "−", op: true },
        { label: "1", text: "1" }, { label: "2", text: "2" }, { label: "3", text: "3" }, { label: "+", text: "+", op: true },
        { label: "0", text: "0" }, { label: ".", text: "." }, { label: "󰁮", icon: true, action: "back", tint: Theme.peach }, { label: "=", action: "enter", tint: Theme.sage, op: true }
    ]
    // 5 rows of 3 left keys then 4 number keys
    readonly property var keys: {
        const left = programmer ? progKeys : sciKeys;
        const out = [];
        for (let r = 0; r < 5; r++)
            out.push(...left.slice(r * 3, r * 3 + 3).map(k => Object.assign({ tint: programmer ? Theme.rose : Theme.sky }, k)), ...numKeys.slice(r * 4, r * 4 + 4));
        return out;
    }

    // small toggle under the display
    component Chip: BrutalBox {
        id: chip

        property string label
        signal toggled

        Layout.preferredWidth: chipText.implicitWidth + 24
        Layout.preferredHeight: 28
        shadow: 2
        radius: 8
        fill: Theme.butter
        pressed: chipArea.pressed

        Text {
            id: chipText

            anchors.centerIn: parent
            text: chip.label
            color: Theme.ink
            font.family: Theme.font
            font.pixelSize: 13
            font.italic: true
        }

        MouseArea {
            id: chipArea

            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: chip.toggled()
        }
    }

    LazyLoader {
        active: Ui.calcOpen

        FloatingWindow {
            id: win

            // after enter the answer sits in the line selected
                        // an operator carries on from it and anything else starts fresh
            property bool fresh: false
            property string lastExpr: ""
            property string error: ""
            property int recall: -1
            readonly property var preview: {
                try {
                    return Engine.evaluate(input.text, { deg: root.degrees, ans: root.ans });
                } catch (e) {
                    return null;
                }
            }

            function continues(text: string): bool {
                return /^\s*(?:[-+*/^!%&|×÷−]|<<|>>|mod\b|xor\b)/.test(text);
            }

            function insert(text: string): void {
                if (fresh) {
                    if (continues(text)) {
                        input.deselect();
                        input.cursorPosition = input.length;
                    } else {
                        input.text = "";
                    }
                } else if (input.selectedText.length) {
                    input.remove(input.selectionStart, input.selectionEnd);
                }
                fresh = false;
                error = "";
                input.insert(input.cursorPosition, text);
                input.forceActiveFocus();
            }

            function enter(): void {
                const expr = input.text.trim();
                if (!expr || fresh)
                    return;
                let v;
                try {
                    v = Engine.evaluate(expr, { deg: root.degrees, ans: root.ans });
                } catch (e) {
                    error = String(e);
                    return;
                }
                const result = Engine.format(v);
                root.history = [{ expr: expr, result: result }].concat(root.history).slice(0, 50);
                root.ans = v;
                lastExpr = expr;
                input.text = result;
                input.selectAll();
                fresh = true;
                recall = -1;
            }

            function press(k: var): void {
                if (k.action === "clear") {
                    input.text = "";
                    fresh = false;
                    error = "";
                } else if (k.action === "back") {
                    if (fresh) {
                        input.text = "";
                        fresh = false;
                    } else if (input.selectedText.length) {
                        input.remove(input.selectionStart, input.selectionEnd);
                    } else if (input.cursorPosition > 0) {
                        input.remove(input.cursorPosition - 1, input.cursorPosition);
                    }
                    error = "";
                } else if (k.action === "enter") {
                    enter();
                } else {
                    insert(k.text);
                }
                input.forceActiveFocus();
            }

            // up down step through earlier sums
            function step(by: int): void {
                const n = Math.max(-1, Math.min(root.history.length - 1, recall + by));
                if (n === recall)
                    return;
                recall = n;
                input.text = n < 0 ? "" : root.history[n].expr;
                input.cursorPosition = input.length;
                fresh = false;
                error = "";
            }

            title: "Calculator"
            implicitWidth: 460
            implicitHeight: 640
            minimumSize: Qt.size(400, 580)
            color: Theme.cream
            onClosed: Ui.calcOpen = false
            Component.onCompleted: input.forceActiveFocus()

            ColumnLayout {
                id: column

                anchors.fill: parent
                anchors.margins: 18
                spacing: 14

                // earlier sums newest at the bottom, clicking one types the answer in
                ListView {
                    id: list

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 2
                    verticalLayoutDirection: ListView.BottomToTop
                    model: root.history

                    delegate: Item {
                        id: row

                        required property var modelData

                        width: ListView.view.width
                        height: 26

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 6
                            anchors.rightMargin: 6
                            spacing: 10

                            Caption {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignRight
                                font.pixelSize: 13
                                text: row.modelData.expr + " ="
                            }

                            Text {
                                Layout.maximumWidth: row.width * 0.45
                                text: row.modelData.result
                                color: Theme.ink
                                font.family: Theme.font
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: 6
                            color: Theme.ink
                            opacity: hover.containsMouse ? 0.07 : 0
                        }

                        MouseArea {
                            id: hover

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.insert(row.modelData.result)
                        }
                    }

                    Caption {
                        anchors.centerIn: parent
                        visible: root.history.length === 0
                        font.pixelSize: 13
                        text: "type a sum, or tap the keys · Enter works it out"
                    }
                }

                // the line you type in and what it comes to
                BrutalBox {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 118
                    fill: Theme.paper

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.IBeamCursor
                        onClicked: input.forceActiveFocus()
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 4

                        // what made the answer, the live answer while typing, or whats wrong
                        Item {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 22

                            Caption {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.min(implicitWidth, parent.width)
                                visible: !win.error
                                font.pixelSize: 14
                                text: win.fresh ? win.lastExpr + " =" : win.preview !== null && Engine.format(win.preview) !== input.text.trim() ? "= " + Engine.format(win.preview) : ""
                            }

                            Rectangle {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                visible: !!win.error
                                width: errText.implicitWidth + 16
                                height: 22
                                radius: 6
                                color: Theme.salmon
                                border.width: Theme.border
                                border.color: Theme.ink

                                Text {
                                    id: errText

                                    anchors.centerIn: parent
                                    text: win.error
                                    color: Theme.ink
                                    font.family: Theme.font
                                    font.pixelSize: 12
                                }
                            }
                        }

                        TextInput {
                            id: input

                            Layout.fillWidth: true
                            horizontalAlignment: TextInput.AlignRight
                            clip: true
                            color: Theme.ink
                            selectionColor: Theme.lavender
                            selectedTextColor: Theme.ink
                            font.family: Theme.font
                            font.pixelSize: 30
                            font.weight: Font.DemiBold
                            focus: true
                            onTextEdited: {
                                win.fresh = false;
                                win.error = "";
                                win.recall = -1;
                            }
                            Keys.onReturnPressed: win.enter()
                            Keys.onEnterPressed: win.enter()
                            Keys.onUpPressed: win.step(1)
                            Keys.onDownPressed: win.step(-1)
                            Keys.onEscapePressed: {
                                if (text) {
                                    text = "";
                                    win.fresh = false;
                                    win.error = "";
                                } else {
                                    Ui.calcOpen = false;
                                }
                            }
                            // an operator typed onto a fresh answer carries on from it
                            Keys.onPressed: event => {
                                if (win.fresh && event.text && win.continues(event.text)) {
                                    deselect();
                                    cursorPosition = length;
                                }
                                event.accepted = false;
                            }
                        }

                        Caption {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignRight
                            font.pixelSize: 12
                            text: Engine.bases(win.preview)
                        }
                    }
                }

                // degrees or radians and which keys show on the left
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Chip {
                        label: root.degrees ? "deg" : "rad"
                        onToggled: {
                            root.degrees = !root.degrees;
                            input.forceActiveFocus();
                        }
                    }

                    Chip {
                        label: root.programmer ? "hex · bits" : "scientific"
                        onToggled: {
                            root.programmer = !root.programmer;
                            input.forceActiveFocus();
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Caption {
                        font.pixelSize: 12
                        text: "↑↓ earlier sums"
                    }
                }

                GridLayout {
                    id: grid

                    // gap between the function keys and the number pad
                    readonly property int gap: 10
                    readonly property real keyWidth: (column.width - 6 * columnSpacing - gap) / 7

                    Layout.fillWidth: true
                    columns: 7
                    rowSpacing: 9
                    columnSpacing: 9

                    Repeater {
                        model: root.keys

                        delegate: BrutalBox {
                            id: key

                            required property var modelData
                            required property int index

                            Layout.preferredWidth: grid.keyWidth
                            Layout.preferredHeight: 44
                            Layout.rightMargin: index % 7 === 2 ? grid.gap : 0
                            shadow: 3
                            radius: 8
                            fill: modelData.tint ?? (modelData.op ? Theme.lavender : Theme.paper)
                            pressed: keyArea.pressed

                            Text {
                                anchors.centerIn: parent
                                text: key.modelData.label
                                color: Theme.ink
                                font.family: key.modelData.icon ? Theme.iconFont : Theme.font
                                font.pixelSize: key.modelData.icon ? 20 : key.modelData.label.length > 2 ? 14 : 19
                                font.weight: key.modelData.op ? Font.Bold : Font.Medium
                            }

                            MouseArea {
                                id: keyArea

                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: win.press(key.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
