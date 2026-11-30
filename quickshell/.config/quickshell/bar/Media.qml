import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs
import qs.components

// middle island with the playing track (or the first player) and prev play next
// hidden when nothing is exposing mpris
BrutalBox {
    id: root

    readonly property var players: Mpris.players.values
    readonly property var player: players.find(p => p.isPlaying) ?? players[0] ?? null

    visible: player !== null
    implicitWidth: row.implicitWidth + 16
    implicitHeight: 40
    fill: Theme.cream

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 10

        IconButton {
            icon: ""
            fill: Theme.paper
            onClicked: {
                if (root.player?.canRaise)
                    root.player.raise();
            }
        }

        Rectangle {
            implicitWidth: 2
            implicitHeight: 20
            color: Theme.ink
            opacity: 0.2
        }

        Text {
            text: root.player ? (root.player.trackTitle || root.player.identity) : ""
            color: Theme.ink
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            font.weight: Font.Bold
            elide: Text.ElideRight
            Layout.maximumWidth: 280
        }

        // artist in the cursive italic
        Text {
            visible: text !== ""
            text: root.player?.trackArtist ?? ""
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 12
            font.italic: true
            elide: Text.ElideRight
            Layout.maximumWidth: 160
        }

        RowLayout {
            spacing: 8

            Glyph {
                icon: ""
                color: Theme.muted
                font.pixelSize: 11
                enabled: root.player?.canGoPrevious ?? false
                onClicked: root.player.previous()
            }

            Glyph {
                icon: root.player?.isPlaying ? "" : ""
                color: Theme.muted
                font.pixelSize: 11
                enabled: root.player?.canTogglePlaying ?? false
                onClicked: root.player.togglePlaying()
            }

            Glyph {
                icon: ""
                color: Theme.muted
                font.pixelSize: 11
                enabled: root.player?.canGoNext ?? false
                onClicked: root.player.next()
            }
        }
    }
}
