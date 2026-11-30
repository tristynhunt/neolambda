pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// network state, polls the ethernet link every 10s plus whichever wifi backend is running
// nmcli if networkmanager is up, otherwise iwctl for each wireless device iwd knows about
Singleton {
    id: root

    property bool wired: false
    property string ssid: ""
    readonly property bool online: wired || ssid !== ""

    Process {
        id: poll
        command: ["sh", "-c", `
            cat /sys/class/net/en*/operstate 2>/dev/null
            if nmcli -t general status >/dev/null 2>&1; then
                nmcli -t -f ACTIVE,SSID dev wifi list --rescan no | sed -n 's/^yes:/Connected network /p'
            else
                for w in /sys/class/net/*/wireless; do
                    [ -e "$w" ] || continue
                    d=\${w%/wireless}
                    iwctl station "\${d##*/}" show
                done
            fi 2>/dev/null`]
        stdout: StdioCollector {
            id: out
            onStreamFinished: {
                const t = out.text.replace(/\x1b\[[0-9;]*m/g, "");
                root.wired = /^up$/m.test(t);
                const m = t.match(/Connected network\s+(.+?)\s*$/m);
                root.ssid = m ? m[1] : "";
            }
        }
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: poll.running = true
    }
}
