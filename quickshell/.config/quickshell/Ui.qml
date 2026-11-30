pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// whats open, shared by the bar, menus and ipc
//   qs ipc call launcher toggle | clipboard | keys | emoji | search <text>
//   qs ipc call power toggle | modes
//   qs ipc call panel toggle
//   qs ipc call widgets toggle
//   qs ipc call calc toggle
Singleton {
    id: root

    property bool launcherOpen: false
    property string launcherMode: "apps"   // apps | clipboard | keys | emoji
    property string launcherQuery: ""      // typed in when it opens (ipc search)
    property bool powerOpen: false
    property bool modesOpen: false        // power mode picker
    property bool screensaverOn: false    // set by the screensaver, Stats polls while its up
    property bool panelOpen: false
    property bool widgetsShown: true
    property bool calcOpen: false         // the calculator window

    // menus open on whichever monitor had focus and stay there
    property var menuScreen: Quickshell.screens[0]

    function focusedScreen(): var {
        const name = Hyprland.focusedMonitor?.name;
        for (const s of Quickshell.screens)
            if (s.name === name)
                return s;
        return Quickshell.screens[0];
    }

    function closeMenus(): void {
        launcherOpen = false;
        powerOpen = false;
        panelOpen = false;
        modesOpen = false;
    }

    // same mode again closes it, a different one rebuilds the launcher so it starts clean
    function openLauncher(mode: string): void {
        powerOpen = false;
        panelOpen = false;
        modesOpen = false;
        if (launcherOpen && launcherMode === mode) {
            launcherOpen = false;
            return;
        }
        if (launcherOpen) {
            launcherOpen = false;
            Qt.callLater(() => openLauncher(mode));
            return;
        }
        menuScreen = focusedScreen();
        launcherMode = mode;
        launcherOpen = true;
    }

    function togglePower(): void {
        const open = !powerOpen;
        closeMenus();
        if (open)
            menuScreen = focusedScreen();
        powerOpen = open;
    }

    function toggleModes(): void {
        const open = !modesOpen;
        closeMenus();
        if (open)
            menuScreen = focusedScreen();
        modesOpen = open;
    }

    function togglePanel(): void {
        const open = !panelOpen;
        closeMenus();
        if (open)
            menuScreen = focusedScreen();
        panelOpen = open;
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            root.openLauncher("apps");
        }

        function clipboard(): void {
            root.openLauncher("clipboard");
        }

        function keys(): void {
            root.openLauncher("keys");
        }

        function emoji(): void {
            root.openLauncher("emoji");
        }

        // opens the launcher with some text already typed in
        function search(text: string): void {
            root.launcherQuery = text;
            root.launcherOpen = false;
            Qt.callLater(() => root.openLauncher("apps"));
        }
    }

    IpcHandler {
        target: "power"

        function toggle(): void {
            root.togglePower();
        }

        function modes(): void {
            root.toggleModes();
        }
    }

    IpcHandler {
        target: "panel"

        function toggle(): void {
            root.togglePanel();
        }
    }

    IpcHandler {
        target: "calc"

        function toggle(): void {
            root.calcOpen = !root.calcOpen;
        }
    }

    IpcHandler {
        target: "widgets"

        function toggle(): void {
            root.widgetsShown = !root.widgetsShown;
        }
    }
}
