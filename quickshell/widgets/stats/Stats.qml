import Quickshell.Io
import QtQuick
import "../.."
import "../../utils"

Item {
    id: root

    property var previousCpu: null
    property string cpuUsage: "--%"
    property string memoryUsage: " --G"

    // https://man7.org/linux/man-pages/man5/proc_stat.5.html
    function updateCpu(contents) {
        const fields = contents.split("\n", 1)[0].trim().split(/\s+/);
        if (fields[0] !== "cpu" || fields.length < 9)
            return;

        let total = 0;
        for (let index = 1; index <= 8; index++)
            total += Number(fields[index]);

        const idle = Number(fields[4]) + Number(fields[5]);
        const previous = root.previousCpu;

        root.previousCpu = {
            total: total,
            idle: idle
        };
        if (!previous)
            return;

        const totalDelta = total - previous.total;
        const idleDelta = idle - previous.idle;
        if (totalDelta <= 0 || idleDelta < 0) {
            root.cpuUsage = "--%";
            return;
        }

        const percentage = (1 - idleDelta / totalDelta) * 100;
        root.cpuUsage = Math.round(Math.max(0, Math.min(100, percentage))) + "%";
    }

    function updateMemory(contents) {
        const totalMatch = contents.match(/^MemTotal:\s+(\d+)/m);
        const availableMatch = contents.match(/^MemAvailable:\s+(\d+)/m);
        if (!totalMatch || !availableMatch)
            return;

        const total = Number(totalMatch[1]) * 1024;
        if (total <= 0)
            return;

        const used = Math.max(0, total - Number(availableMatch[1]) * 1024);
        root.memoryUsage = ByteUtils.formatBytes(used);
    }

    width: statsIcon.width + usageText.implicitWidth + 4

    BarIcon {
        id: statsIcon

        anchors.right: parent.right
        height: parent.height
        text: ""
    }

    Text {
        id: usageText

        anchors.right: statsIcon.left
        anchors.verticalCenter: parent.verticalCenter
        color: Style.fg
        font.family: Style.fontFamily
        font.pixelSize: 11
        lineHeight: 12
        lineHeightMode: Text.FixedHeight
        textFormat: Text.PlainText
        text: root.cpuUsage.padStart(4, " ") + "\n" + root.memoryUsage
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: htop.running = true
    }

    FileView {
        id: cpuStats

        path: "/proc/stat"
        preload: true
        onLoaded: root.updateCpu(cpuStats.text())
        onLoadFailed: {
            root.previousCpu = null;
            root.cpuUsage = "--%";
        }
    }

    FileView {
        id: memoryStats

        path: "/proc/meminfo"
        preload: true
        onLoaded: root.updateMemory(memoryStats.text())
        onLoadFailed: root.memoryUsage = " --G"
    }

    Process {
        id: htop
        command: ["kitty", "--title", "waybar-htop", "htop"]
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            cpuStats.reload();
            memoryStats.reload();
        }
    }
}
