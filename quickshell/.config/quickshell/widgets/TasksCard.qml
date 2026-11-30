import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs
import qs.components

// task list saved to ~/.local/state/neo/tasks.json
// enter or + adds, click the box to tick it off, hover for x to remove
BrutalBox {
    id: root

    // Desktop.qml only lets the widgets take the keyboard while this is true
    readonly property bool typing: inputHover.hovered || input.activeFocus

    property var tasks: []   // [{ text, done }]
    readonly property string file: Quickshell.env("HOME") + "/.local/state/neo/tasks.json"
    readonly property int active: tasks.filter(t => !t.done).length

    function save(): void {
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf "%s" "$2" > "$1"', "sh", file, JSON.stringify(tasks)]);
    }

    function add(text: string): void {
        if (text.trim() === "")
            return;
        tasks = tasks.concat([{
                text: text.trim(),
                done: false
            }]);
        save();
    }

    function toggle(i: int): void {
        const t = tasks.slice();
        t[i] = {
            text: t[i].text,
            done: !t[i].done
        };
        tasks = t;
        save();
    }

    function remove(i: int): void {
        tasks = tasks.filter((_, j) => j !== i);
        save();
    }

    fill: Theme.paper

    Process {
        running: true
        command: ["cat", root.file]
        stdout: StdioCollector {
            id: loaded
            onStreamFinished: {
                try {
                    root.tasks = JSON.parse(loaded.text);
                } catch (e) {}
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        RowLayout {
            spacing: 8

            Glyph {
                icon: ""
                interactive: false
                font.pixelSize: 14
            }

            Text {
                text: "Tasks"
                color: Theme.ink
                font.family: Theme.font
                font.pixelSize: 15
                font.weight: Font.Bold
            }

            Item {
                Layout.fillWidth: true
            }

            Caption {
                text: root.active + " active"
            }
        }

        BrutalBox {
            Layout.fillWidth: true
            Layout.rightMargin: 3
            implicitHeight: 42
            radius: 8
            shadow: 3
            fill: Theme.cream

            HoverHandler {
                id: inputHover
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 8
                spacing: 8

                TextInput {
                    id: input

                    Layout.fillWidth: true
                    color: Theme.ink
                    font.family: Theme.font
                    font.pixelSize: 13
                    selectionColor: Theme.accent
                    clip: true
                    onAccepted: {
                        root.add(text);
                        text = "";
                    }

                    Text {
                        visible: input.text === "" && !input.activeFocus
                        text: "What needs to be done?"
                        color: Theme.muted
                        font.family: Theme.font
                        font.pixelSize: 13
                        font.italic: true
                    }
                }

                IconButton {
                    icon: "+"
                    fill: Theme.accent
                    onClicked: {
                        root.add(input.text);
                        input.text = "";
                    }
                }
            }
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentHeight: list.implicitHeight
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: list

                width: parent.width
                spacing: 4

                Caption {
                    visible: root.tasks.length === 0
                    text: "Nothing to do. Add something above."
                    topPadding: 6
                }

                Repeater {
                    model: root.tasks

                    Item {
                        id: task

                        required property var modelData
                        required property int index

                        width: list.width
                        height: 34

                        HoverHandler {
                            id: hover
                        }

                        Rectangle {
                            id: box

                            anchors.left: parent.left
                            anchors.leftMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20
                            height: 20
                            radius: 5
                            color: task.modelData.done ? Theme.sage : Theme.paper
                            border.width: Theme.border
                            border.color: Theme.ink

                            Glyph {
                                anchors.centerIn: parent
                                visible: task.modelData.done
                                icon: ""
                                interactive: false
                                font.pixelSize: 10
                            }

                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -4
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.toggle(task.index)
                            }
                        }

                        Text {
                            anchors.left: box.right
                            anchors.leftMargin: 12
                            anchors.right: remove.left
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: task.modelData.text
                            color: task.modelData.done ? Theme.muted : Theme.ink
                            font.family: Theme.font
                            font.pixelSize: 13
                            font.weight: Font.Bold
                            font.strikeout: task.modelData.done
                            font.italic: task.modelData.done
                            elide: Text.ElideRight
                        }

                        Glyph {
                            id: remove

                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            visible: hover.hovered
                            icon: ""
                            font.pixelSize: 12
                            color: Theme.muted
                            onClicked: root.remove(task.index)
                        }
                    }
                }
            }
        }
    }
}
