// Quickshell dashboard: Everforest. Toggle with Super+D.
// Run in a terminal to see errors:  quickshell
// Toggle from anywhere:             qs ipc call dashboard toggle

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root

    // ---- State ----
    property bool shown: false
    property string nowPlaying: "..."
    property string ram: "..."
    property string load: "..."
    property string disks: "..."
    property string vpn: "..."
    property string tailnet: "..."
    property string updates: "..."
    property string weather: "..."

    // ---- Everforest palette ("#AARRGGBB" or "#RRGGBB") ----
    readonly property color bg:     "#e62d353b"
    readonly property color bg3:    "#475258"
    readonly property color fg:     "#d3c6aa"
    readonly property color green:  "#a7c080"
    readonly property color aqua:   "#83c092"
    readonly property color blue:   "#7fbbb3"
    readonly property color yellow: "#dbbc7f"
    readonly property color grey:   "#859289"
    readonly property string font: "JetBrainsMono Nerd Font"

    // ---- Remote control: qs ipc call dashboard toggle ----
    IpcHandler {
        target: "dashboard"
        function toggle(): void { root.shown = !root.shown }
    }

    // ---- Clock ----
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // ==== Data sources: each Process runs a command and stores its output ====

    // What cmus is playing
    Process {
        id: cmusProc
        command: ["cmus-remote", "-Q"]
        stdout: StdioCollector {
            onStreamFinished: root.nowPlaying = root.parseCmus(this.text)
        }
    }

    function parseCmus(text) {
        if (!text || text.trim() === "") return "cmus is not running";
        let status = "", artist = "", title = "", file = "";
        for (const line of text.split("\n")) {
            if (line.startsWith("status ")) status = line.slice(7);
            else if (line.startsWith("tag artist ")) artist = line.slice(11);
            else if (line.startsWith("tag title ")) title = line.slice(10);
            else if (line.startsWith("file ")) file = line.slice(5);
        }
        if (status === "stopped") return "Stopped";
        let name = title !== "" ? (artist !== "" ? artist + " — " + title : title)
                                : file.split("/").pop();
        return (status === "paused" ? "Paused: " : "") + name;
    }

    // RAM in GB, and load average out of the number of CPU threads
    Process {
        id: statsProc
        command: ["sh", "-c",
            "free -m | awk '/^Mem:/ {printf \"%.1f / %.0f GB\", $3/1024, $2/1024}'; echo; " +
            "printf '%s / %s' \"$(cut -d' ' -f1 /proc/loadavg)\" \"$(nproc)\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n");
                root.ram = lines[0] || "?";
                root.load = lines[1] || "?";
            }
        }
    }

    // Disk space on the system drive, /data and the Toshiba (if plugged in)
    Process {
        id: diskProc
        command: ["sh", "-c",
            "for m in / /data /mnt/toshiba; do " +
            "if mountpoint -q \"$m\"; then printf '%-13s %s\\n' \"$m\" \"$(df -h --output=used,size,pcent \"$m\" | tail -1)\"; " +
            "else printf '%-13s not mounted\\n' \"$m\"; fi; done"]
        stdout: StdioCollector {
            onStreamFinished: root.disks = this.text.trim() || "?"
        }
    }

    // VPN (AirVPN on wg0) and how many Tailscale devices are online
    Process {
        id: netProc
        command: ["sh", "-c",
            "if ip link show wg0 >/dev/null 2>&1; then echo 'connected (wg0)'; else echo 'down'; fi; " +
            "tailscale status 2>/dev/null | awk '$1 ~ /^100\\./ {t++; if ($0 !~ /offline/) o++} " +
            "END {printf \"%d / %d devices online\", o, t}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n");
                root.vpn = lines[0] || "?";
                root.tailnet = lines[1] || "?";
            }
        }
    }

    // Package updates waiting (checkupdates comes from pacman-contrib; it changes nothing)
    Process {
        id: updatesProc
        command: ["sh", "-c",
            "if command -v checkupdates >/dev/null; then echo \"$(checkupdates 2>/dev/null | wc -l) waiting\"; " +
            "else echo 'install pacman-contrib'; fi"]
        stdout: StdioCollector {
            onStreamFinished: root.updates = this.text.trim() || "?"
        }
    }

    // Weather for Tirana from wttr.in (metric): temperature + condition
    Process {
        id: weatherProc
        command: ["curl", "-s", "--max-time", "10", "wttr.in/Tirana?m&format=%t+%C"]
        stdout: StdioCollector {
            onStreamFinished: root.weather = this.text.trim() || "unavailable"
        }
    }

    // ==== Timers: how often each source refreshes ====

    // Every 2 s while open: music, RAM, load
    Timer {
        interval: 2000
        running: root.shown
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            cmusProc.running = true;
            statsProc.running = true;
        }
    }

    // Every minute while open: disks, VPN, Tailscale
    Timer {
        interval: 60000
        running: root.shown
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            diskProc.running = true;
            netProc.running = true;
        }
    }

    // Every 30 minutes, always (they use the internet, so not too often): updates, weather
    Timer {
        interval: 1800000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            updatesProc.running = true;
            weatherProc.running = true;
        }
    }

    // ==== The window ====
    PanelWindow {
        visible: root.shown
        anchors {
            top: true
            right: true
        }
        margins {
            top: 40
            right: 40
        }
        implicitWidth: 480
        implicitHeight: card.implicitHeight
        color: "transparent"

        Rectangle {
            id: card
            anchors.left: parent.left
            anchors.right: parent.right
            implicitHeight: content.implicitHeight + 48
            radius: 16
            color: root.bg
            border.color: root.green
            border.width: 2

            ColumnLayout {
                id: content
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 24
                spacing: 6

                // Time and date
                Text {
                    text: Qt.formatDateTime(clock.date, "hh:mm")
                    color: root.fg
                    font.family: root.font
                    font.pixelSize: 72
                    font.bold: true
                }
                Text {
                    text: Qt.formatDateTime(clock.date, "dddd, d MMMM") + "   " + root.weather
                    color: root.green
                    font.family: root.font
                    font.pixelSize: 18
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Divider {}

                Text {
                    text: "Music    " + root.nowPlaying
                    color: root.aqua
                    font.family: root.font
                    font.pixelSize: 15
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Divider {}

                Text {
                    text: "RAM      " + root.ram + "\nLoad     " + root.load
                    color: root.fg
                    font.family: root.font
                    font.pixelSize: 15
                }
                Text {
                    text: root.disks
                    color: root.grey
                    font.family: root.font
                    font.pixelSize: 14
                }

                Divider {}

                Text {
                    text: "VPN      " + root.vpn + "\nTailnet  " + root.tailnet
                    color: root.blue
                    font.family: root.font
                    font.pixelSize: 15
                }
                Text {
                    text: "Updates  " + root.updates
                    color: root.yellow
                    font.family: root.font
                    font.pixelSize: 15
                }
            }
        }
    }

    // A thin line between sections (a small reusable component)
    component Divider: Rectangle {
        Layout.fillWidth: true
        Layout.topMargin: 6
        Layout.bottomMargin: 6
        implicitHeight: 1
        color: "#475258"        // Everforest bg3 (inline components can't see the root's properties)
    }
}
