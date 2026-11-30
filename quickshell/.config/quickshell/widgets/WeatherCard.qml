import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

// current weather from the Weather service
BrutalBox {
    id: root

    fill: Theme.paper

    component Chip: BrutalBox {
        id: chip

        property string label
        property color tint

        implicitWidth: chipText.implicitWidth + 16
        implicitHeight: 20
        radius: 10
        shadow: 2
        fill: tint

        Text {
            id: chipText
            anchors.centerIn: parent
            text: chip.label
            color: Theme.ink
            font.family: Theme.font
            font.pixelSize: 10
            font.weight: Font.Bold
            font.italic: true
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        Glyph {
            icon: Weather.icon
            interactive: false
            font.pixelSize: 30
        }

        Text {
            text: Weather.ready ? Weather.temp + "°" : "--°"
            color: Theme.ink
            font.family: Theme.font
            font.pixelSize: 34
            font.weight: Font.Bold
        }

        Rectangle {
            implicitWidth: 2
            Layout.fillHeight: true
            color: Theme.ink
            opacity: 0.2
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            RowLayout {
                spacing: 6

                Glyph {
                    icon: ""
                    interactive: false
                    font.pixelSize: 12
                }

                Text {
                    text: Weather.place
                    color: Theme.ink
                    font.family: Theme.font
                    font.pixelSize: 13
                    font.weight: Font.Bold
                }
            }

            Caption {
                text: Weather.ready ? Weather.condition : "fetching…"
                color: Theme.ink
                font.pixelSize: 12
            }

            RowLayout {
                spacing: 8

                Chip {
                    label: Weather.humidity + "% humid"
                    tint: Theme.lavender
                }

                Chip {
                    label: Weather.wind + " km/h"
                    tint: Theme.sage
                }
            }
        }
    }
}
