pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs

// system numbers for the control panel and screensaver
// cpu, memory, disk and uptime refresh every 2s but only while one of those is up
// host, kernel, package count and hyprland version load once
Singleton {
    id: root

    property real cpu: 0      // 0 to 1
    property real mem: 0      // 0 to 1
    property real disk: 0     // 0 to 1, for /
    property string uptime: ""
    property string host: ""
    property string kernel: ""
    property string wm: "Hyprland"
    property int packages: 0
    property var last: null

    function parse(text: string): void {
        const lines = text.trim().split("\n");
        // /proc/stat is user nice system idle iowait irq softirq steal...
        const c = lines[0].split(/\s+/).slice(1).map(Number);
        const idle = c[3] + c[4];
        const total = c.reduce((a, b) => a + b, 0);
        if (last && total > last.total)
            cpu = 1 - (idle - last.idle) / (total - last.total);
        last = {
            idle: idle,
            total: total
        };
        const memTotal = parseInt(lines[1].split(/\s+/)[1]);
        const memAvail = parseInt(lines[2].split(/\s+/)[1]);
        mem = 1 - memAvail / memTotal;
        const up = parseFloat(lines[3]);
        uptime = Math.floor(up / 3600) + "H " + Math.floor(up % 3600 / 60) + "M";
        const df = lines[4].split(/\s+/);
        disk = parseInt(df[2]) / (parseInt(df[2]) + parseInt(df[3]));
    }

    Process {
        id: poll
        command: ["sh", "-c", "head -1 /proc/stat; grep -E '^(MemTotal|MemAvailable):' /proc/meminfo; cut -d' ' -f1 /proc/uptime; df -P / | tail -1"]
        stdout: StdioCollector {
            id: pollOut
            onStreamFinished: root.parse(pollOut.text)
        }
    }

    Timer {
        interval: 2000
        running: Ui.panelOpen || Ui.screensaverOn
        repeat: true
        triggeredOnStart: true
        onTriggered: poll.running = true
    }

    Process {
        running: true
        command: ["sh", "-c", "cat /proc/sys/kernel/hostname; uname -r; pacman -Qq | wc -l; hyprctl version -j | jq -r '.tag // empty'"]
        stdout: StdioCollector {
            id: once
            onStreamFinished: {
                const l = once.text.trim().split("\n");
                root.host = l[0] ?? "";
                root.kernel = l[1] ?? "";
                root.packages = parseInt(l[2]) || 0;
                const v = (l[3] ?? "").replace(/^v/, "").split("-")[0];
                root.wm = v ? "Hyprland " + v : "Hyprland";
            }
        }
    }
}
