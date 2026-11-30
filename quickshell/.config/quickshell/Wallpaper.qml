import QtQuick
import Quickshell
import Quickshell.Wayland
import qs

// background on every screen, Theme.wallpaper if set or a soft sunset gradient
Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData

        screen: modelData
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: Theme.cream
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "neo-wallpaper"

        Image {
            anchors.fill: parent
            visible: Theme.wallpaper !== ""
            source: Theme.wallpaper
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }

        Canvas {
            anchors.fill: parent
            visible: Theme.wallpaper === ""
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                const sky = ctx.createLinearGradient(0, 0, width * 0.55, height);
                sky.addColorStop(0.0, "#A9BDD8");
                sky.addColorStop(0.45, "#E6BBAC");
                sky.addColorStop(0.75, "#F3D5C0");
                sky.addColorStop(1.0, "#F7EADB");
                ctx.fillStyle = sky;
                ctx.fillRect(0, 0, width, height);

                const glow = ctx.createRadialGradient(width * 0.62, height * 0.32, 0, width * 0.62, height * 0.32, width * 0.45);
                glow.addColorStop(0, "rgba(247, 172, 140, 0.55)");
                glow.addColorStop(1, "rgba(247, 172, 140, 0)");
                ctx.fillStyle = glow;
                ctx.fillRect(0, 0, width, height);
            }
        }
    }
}
