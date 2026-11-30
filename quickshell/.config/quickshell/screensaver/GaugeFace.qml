import QtQuick
import QtQuick.Layouts
import qs

// one live number for a stats card, icon and label, big percentage and a sliding ink bar
// goes inside a drifter in ScreenSaver.qml and fills it
ColumnLayout {
    id: gauge

    property string label
    property string icon
    property real value // 0 to 1

    anchors.fill: parent
    anchors.margins: 14
    spacing: 8

    RowLayout {
        spacing: 8

        Text {
            text: gauge.icon
            color: Theme.ink
            font.family: Theme.iconFont
            font.pixelSize: 16
        }

        Text {
            Layout.fillWidth: true
            text: gauge.label
            color: Theme.ink
            font.family: Theme.font
            font.pixelSize: 13
            font.italic: true
        }

        Text {
            text: Math.round(gauge.value * 100) + "%"
            color: Theme.ink
            font.family: Theme.font
            font.pixelSize: 22
            font.weight: Font.Bold
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 14
        radius: 7
        color: Theme.paper
        border.width: Theme.border
        border.color: Theme.ink

        Rectangle {
            x: 3
            y: 3
            height: parent.height - 6
            width: Math.max(0, (parent.width - 6) * Math.min(1, gauge.value))
            radius: 4
            color: Theme.ink

            Behavior on width {
                NumberAnimation {
                    duration: 600
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
