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

    // ---- Everforest palette ("#AARRGGBB" or "#RRGGBB") ----
    readonly property color bg:    "#e62d353b"
    readonly property color bg3:   "#475258"
    readonly property color fg:    "#d3c6aa"
    readonly property color green: "#a7c080"
    readonly property color aqua:  "#83c092"
    readonly property color grey:  "#859289"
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

    // ---- What cmus is playing ----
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

    // ---- RAM and load ----
    Process {
        id: statsProc
        command: ["sh", "-c",
            "free -m | awk '/^Mem:/ {printf \"%d / %d MB\", $3, $2}'; echo; cut -d' ' -f1 /proc/loadavg"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.trim().split("\n");
                root.ram = lines[0] || "?";
                root.load = lines[1] || "?";
            }
        }
    }

    // Refresh every 2 seconds while open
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

    // ---- The window ----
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
        implicitWidth: 440
        implicitHeight: 300
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 16
            color: root.bg
            border.color: root.green
            border.width: 2

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 6

                Text {
                    text: Qt.formatDateTime(clock.date, "hh:mm")
                    color: root.fg
                    font.family: root.font
                    font.pixelSize: 72
                    font.bold: true
                }
                Text {
                    text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
                    color: root.green
                    font.family: root.font
                    font.pixelSize: 20
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.topMargin: 8
                    Layout.bottomMargin: 8
                    implicitHeight: 1
                    color: root.bg3
                }
                Text {
                    text: "Music  " + root.nowPlaying
                    color: root.aqua
                    font.family: root.font
                    font.pixelSize: 16
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    text: "RAM    " + root.ram
                    color: root.grey
                    font.family: root.font
                    font.pixelSize: 16
                }
                Text {
                    text: "Load   " + root.load
                    color: root.grey
                    font.family: root.font
                    font.pixelSize: 16
                }
            }
        }
    }
}
