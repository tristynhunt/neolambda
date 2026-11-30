pragma Singleton

import QtQuick
import Quickshell

// the palette and shape rules every widget shares
Singleton {
    readonly property color ink: "#1B1A19"
    readonly property color cream: "#F0E6DA"
    readonly property color paper: "#FBF5EE"
    readonly property color sand: "#E6DACB"
    readonly property color muted: "#7A6E66"
    readonly property color peach: "#FFB27A"
    readonly property color salmon: "#FF9F8F"
    readonly property color sage: "#BFD89B"
    readonly property color lavender: "#D6B8EE"
    readonly property color butter: "#F2C14E"
    readonly property color sky: "#9CC7EE"
    readonly property color rose: "#F6C3D3"

    // main highlight for the active workspace, selected rows and the power button
    readonly property color accent: lavender

    readonly property int radius: 10
    readonly property int border: 2
    readonly property int shadow: 4

    readonly property string font: "Maple Mono NF"
    readonly property string iconFont: "Symbols Nerd Font Mono"
    readonly property int fontSize: 13

    // full path to an image if you want one instead of the gradient wallpaper
    readonly property string wallpaper: ""

    // helpers live in ~/.local/bin, full path so they run whatever PATH qs started with
    function bin(name: string): string {
        return Quickshell.env("HOME") + "/.local/bin/" + name;
    }
}
