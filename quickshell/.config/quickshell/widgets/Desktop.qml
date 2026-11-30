import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.components

// desktop widgets under your windows so they show on empty workspaces
// tasks, timer, now playing, clock, calendar and weather, super ctrl space hides them
// they go on NEO_WIDGET_SCREEN if you set it, otherwise the first screen
PanelWindow {
    id: root

    readonly property int edge: 16
    readonly property int gap: 18
    // laid out for 1536x814 (a 1080p screen at 1.25 minus the bar) and shrunk for anything smaller
        // set NEO_WIDGET_SCALE in your hosts file to size it by hand
    readonly property real k: Number(Quickshell.env("NEO_WIDGET_SCALE")) || Math.min(1, width / 1536, height / 814)

    screen: {
        for (const s of Quickshell.screens)
            if (s.name === Quickshell.env("NEO_WIDGET_SCREEN"))
                return s;
        return Quickshell.screens[0];
    }
    visible: Ui.widgetsShown
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    // respects the bars reserved strip so the widgets start below it
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "neo-widgets"
    // only takes the keyboard while youre typing a task
        // otherwise a focusable layer on an empty workspace keeps focus and new windows dont get it
    WlrLayershell.keyboardFocus: tasks.typing ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    Item {
        width: root.width / root.k
        height: root.height / root.k
        scale: root.k
        transformOrigin: Item.TopLeft

        TasksCard {
            id: tasks
            x: root.edge
            y: root.edge
            width: 380
            height: 290
        }

        TimerCard {
            x: root.edge
            y: tasks.y + tasks.height + root.gap
            width: 380
            height: 230
        }

        MediaCard {
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.edge
            width: 420
            height: 136
        }

        ClockCard {
            id: clockCard
            anchors.right: parent.right
            anchors.rightMargin: root.edge + Theme.shadow
            y: root.edge
            width: 350
            height: 132
        }

        CalendarCard {
            id: calendar
            anchors.right: parent.right
            anchors.rightMargin: root.edge + Theme.shadow
            y: clockCard.y + clockCard.height + root.gap
            width: 350
            height: 330
        }

        WeatherCard {
            anchors.right: parent.right
            anchors.rightMargin: root.edge + Theme.shadow
            y: calendar.y + calendar.height + root.gap
            width: 350
            height: 110
        }
    }
}
