import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components

// analog clock with a hard shadow, a greeting, the time and the date
BrutalBox {
    id: root

    readonly property int h: clock.hours
    readonly property int m: clock.minutes
    readonly property int s: clock.seconds
    readonly property string greeting: h < 5 ? "Good night" : h < 12 ? "Good morning" : h < 17 ? "Good afternoon" : "Good evening"

    fill: Theme.paper

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    component Hand: Rectangle {
        property real turn
        property real length

        x: 46 - width / 2
        y: 46 - length
        height: length
        radius: width / 2
        antialiasing: true
        transform: Rotation {
            origin.x: width / 2
            origin.y: length
            angle: turn
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 18

        Item {
            Layout.preferredWidth: 96
            Layout.preferredHeight: 96

            Rectangle {
                x: 4
                y: 4
                width: 92
                height: 92
                radius: 46
                color: Theme.ink
            }

            Rectangle {
                width: 92
                height: 92
                radius: 46
                color: Theme.paper
                border.width: Theme.border
                border.color: Theme.ink

                Repeater {
                    model: 12

                    Rectangle {
                        required property int index

                        width: index % 3 === 0 ? 3 : 2
                        height: index % 3 === 0 ? 9 : 5
                        x: 46 - width / 2
                        y: 5
                        color: Theme.ink
                        antialiasing: true
                        transform: Rotation {
                            origin.x: width / 2
                            origin.y: 41
                            angle: index * 30
                        }
                    }
                }

                Hand {
                    width: 4
                    length: 24
                    color: Theme.ink
                    turn: (root.h % 12 + root.m / 60) * 30
                }

                Hand {
                    width: 3
                    length: 34
                    color: Theme.ink
                    turn: (root.m + root.s / 60) * 6
                }

                Hand {
                    width: 1.5
                    length: 38
                    color: "#C4473A"
                    turn: root.s * 6
                }

                Rectangle {
                    x: 42
                    y: 42
                    width: 8
                    height: 8
                    radius: 4
                    color: Theme.ink
                }
            }
        }

        Rectangle {
            implicitWidth: 2
            Layout.fillHeight: true
            color: Theme.ink
            opacity: 0.2
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6

            RowLayout {
                spacing: 6

                Glyph {
                    icon: root.h >= 6 && root.h < 18 ? "" : ""
                    interactive: false
                    font.pixelSize: 12
                    color: "#C8692A"
                }

                Caption {
                    text: root.greeting + ", " + Quickshell.env("USER")
                    color: Theme.ink
                    font.pixelSize: 12
                }
            }

            RowLayout {
                spacing: 10

                Text {
                    text: Qt.formatDateTime(clock.date, "h:mm")
                    color: Theme.ink
                    font.family: Theme.font
                    font.pixelSize: 36
                    font.weight: Font.Bold
                }

                BrutalBox {
                    implicitWidth: ampm.implicitWidth + 12
                    implicitHeight: 20
                    radius: 6
                    shadow: 2
                    fill: Theme.accent

                    Text {
                        id: ampm
                        anchors.centerIn: parent
                        text: Qt.formatDateTime(clock.date, "AP")
                        color: Theme.ink
                        font.family: Theme.font
                        font.pixelSize: 10
                        font.weight: Font.Bold
                    }
                }
            }

            Caption {
                text: Qt.formatDateTime(clock.date, "dddd, MMMM d")
                font.pixelSize: 12
            }
        }
    }
}
