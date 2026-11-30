pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// the notification daemon, new ones pop up unless do not disturb is on (critical ones always do)
// everything stays in history until dismissed
//   qs ipc call notifs dismiss | dismissAll | dnd | invoke | restore
Singleton {
    id: root

    property bool dnd: false
    property var shownIds: []
    readonly property var history: server.trackedNotifications.values   // oldest first
    // built from history so a dismissed one leaves the screen by itself
    readonly property var popups: history.filter(n => shownIds.includes(n.id)).reverse().slice(0, 5)
    readonly property var latest: popups[0] ?? history[history.length - 1] ?? null

    function show(n: var): void {
        if (!shownIds.includes(n.id))
            shownIds = shownIds.concat([n.id]);
    }

    function hide(n: var): void {
        shownIds = shownIds.filter(id => id !== n.id);
    }

    // runs the default action (usually opening the app), otherwise dismisses it
    function invoke(n: var): void {
        const action = n.actions.find(a => a.identifier === "default") ?? n.actions[0];
        if (action)
            action.invoke();
        else
            n.dismiss();
    }

    NotificationServer {
        id: server

        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: n => {
            n.tracked = true;
            if (!root.dnd || n.urgency === NotificationUrgency.Critical)
                root.show(n);
        }
    }

    IpcHandler {
        target: "notifs"

        function dismiss(): void {
            root.latest?.dismiss();
        }

        function dismissAll(): void {
            for (const n of root.history.slice())
                n.dismiss();
        }

        function dnd(): void {
            root.dnd = !root.dnd;
            if (root.dnd)
                root.shownIds = [];
        }

        function invoke(): void {
            if (root.latest)
                root.invoke(root.latest);
        }

        function restore(): void {
            const n = root.history[root.history.length - 1];
            if (n)
                root.show(n);
        }
    }
}
