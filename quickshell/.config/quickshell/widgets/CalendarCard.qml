import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components

// month calendar, arrows change month and clicking the month name jumps back to today
BrutalBox {
    id: root

    property date shown: new Date()
    readonly property int year: shown.getFullYear()
    readonly property int month: shown.getMonth()
    readonly property var cells: {
        const start = new Date(year, month, 1 - new Date(year, month, 1).getDay());
        const out = [];
        for (let i = 0; i < 42; i++)
            out.push(new Date(start.getFullYear(), start.getMonth(), start.getDate() + i));
        return out;
    }

    function isToday(d: date): bool {
        const t = clock.date;
        return d.getDate() === t.getDate() && d.getMonth() === t.getMonth() && d.getFullYear() === t.getFullYear();
    }

    fill: Theme.paper

    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 10

        RowLayout {
            Layout.fillWidth: true

            Text {
                text: Qt.formatDate(root.shown, "MMMM yyyy")
                color: Theme.ink
                font.family: Theme.font
                font.pixelSize: 18
                font.weight: Font.Bold

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.shown = new Date()
                }
            }

            Item {
                Layout.fillWidth: true
            }

            IconButton {
                icon: ""
                radius: 14
                fill: Theme.rose
                onClicked: root.shown = new Date(root.year, root.month - 1, 1)
            }

            IconButton {
                icon: ""
                radius: 14
                fill: Theme.sage
                onClicked: root.shown = new Date(root.year, root.month + 1, 1)
            }
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 7
            rowSpacing: 2
            columnSpacing: 2

            Repeater {
                model: ["SU", "MO", "TU", "WE", "TH", "FR", "SA"]

                Caption {
                    required property string modelData

                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    font.pixelSize: 10
                }
            }

            Repeater {
                model: root.cells

                Item {
                    id: cell

                    required property var modelData
                    readonly property bool inMonth: modelData.getMonth() === root.month
                    readonly property bool weekend: modelData.getDay() === 0 || modelData.getDay() === 6
                    readonly property bool today: root.isToday(modelData)

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    BrutalBox {
                        anchors.centerIn: parent
                        width: 30
                        height: 30
                        radius: 15
                        shadow: 2
                        visible: cell.today
                        fill: Theme.sage
                    }

                    Text {
                        anchors.centerIn: parent
                        text: cell.modelData.getDate()
                        color: cell.today || (cell.inMonth && !cell.weekend) ? Theme.ink : Theme.muted
                        opacity: cell.inMonth ? 1 : 0.45
                        font.family: Theme.font
                        font.pixelSize: 12
                        font.weight: cell.today ? Font.Bold : Font.Normal
                        font.italic: !cell.inMonth
                    }
                }
            }
        }
    }
}
