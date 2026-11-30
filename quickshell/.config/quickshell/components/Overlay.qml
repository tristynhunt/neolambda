import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs

// full screen layer for menus on Ui.menuScreen
// it takes the keyboard and clicking the backdrop or another monitor emits dismissed()
PanelWindow {
    id: root

    signal dismissed

    screen: Ui.menuScreen
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "neo-menu"

    HyprlandFocusGrab {
        windows: [root]
        active: true
        onCleared: root.dismissed()
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.dismissed()
    }
}
