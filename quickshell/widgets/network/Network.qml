import Quickshell.Io
import Quickshell.Networking as Net
import QtQuick
import "../.."
import "../../utils"

Item {
    id: root

    readonly property var devices: Net.Networking.devices?.values ?? []
    readonly property var wiredDevice: devices.find(function (device) {
        return device.type === Net.DeviceType.Wired && device.connected;
    }) ?? null
    readonly property var wifiDevice: devices.find(function (device) {
        return device.type === Net.DeviceType.Wifi;
    }) ?? null
    readonly property var wifiNetwork: {
        const networks = root.wifiDevice?.networks?.values ?? [];
        return networks.find(function (network) {
            return network.connected;
        }) ?? null;
    }
    readonly property bool connected: root.wiredDevice !== null || root.wifiNetwork !== null
    readonly property string interfaceName: root.wiredDevice?.name ?? root.wifiNetwork?.device?.name ?? ""
    property var previousSample: null
    property real uploadRate: 0
    property real downloadRate: 0

    onInterfaceNameChanged: root.resetRates()

    function resetRates() {
        root.previousSample = null;
        root.uploadRate = 0;
        root.downloadRate = 0;
    }

    function updateRates(contents) {
        for (const line of contents.trim().split("\n")) {
            const fields = line.trim().split(/[:\s]+/);
            if (fields[0] !== root.interfaceName)
                continue;

            const sample = {
                received: Number(fields[1]),
                sent: Number(fields[9]),
                time: Date.now()
            };
            const previous = root.previousSample;
            const seconds = previous ? (sample.time - previous.time) / 1000 : 0;
            if (seconds > 0) {
                root.uploadRate = Math.max(0, sample.sent - previous.sent) / seconds;
                root.downloadRate = Math.max(0, sample.received - previous.received) / seconds;
            }
            root.previousSample = sample;
            return;
        }
        root.resetRates();
    }

    function signalStrength() {
        const strength = root.wifiNetwork?.signalStrength ?? 0;
        return Math.round(strength > 1 ? strength : strength * 100);
    }

    function connectivityText() {
        switch (Net.Networking.connectivity) {
        case Net.NetworkConnectivity.Full:
            return "Internet connected";
        case Net.NetworkConnectivity.Limited:
            return "Limited internet access";
        case Net.NetworkConnectivity.Portal:
            return "Sign-in required";
        case Net.NetworkConnectivity.None:
            return "No internet access";
        default:
            return "Internet status unknown";
        }
    }

    function details() {
        if (Net.Networking.backend === Net.NetworkBackendType.None)
            return "NetworkManager unavailable";

        const lines = [];
        if (root.wiredDevice)
            lines.push("Wired");
        if (root.wifiNetwork)
            lines.push("Wi-Fi: " + root.wifiNetwork.name + " (" + root.signalStrength() + "%)");
        if (lines.length === 0)
            return "Disconnected";

        lines.push(root.connectivityText());
        return lines.join("\n");
    }

    width: networkIcon.width + (root.connected ? speedText.implicitWidth + 4 : 0)

    BarIcon {
        id: networkIcon

        anchors.right: parent.right
        height: parent.height
        color: {
            if (!root.connected)
                return Style.red;
            if (Net.Networking.connectivity === Net.NetworkConnectivity.Limited || Net.Networking.connectivity === Net.NetworkConnectivity.Portal)
                return Style.orange;
            return Style.fg;
        }
        text: {
            if (root.wiredDevice)
                return "";
            if (!root.wifiNetwork)
                return "󰤮";

            const strength = root.signalStrength();
            if (strength >= 80)
                return "󰤨";
            if (strength >= 60)
                return "󰤥";
            if (strength >= 40)
                return "󰤢";
            if (strength >= 20)
                return "󰤟";
            return "󰤯";
        }
    }

    Text {
        id: speedText
        visible: root.connected

        anchors.right: networkIcon.left
        anchors.rightMargin: -4
        anchors.verticalCenter: parent.verticalCenter
        color: Style.fg
        font.family: Style.fontFamily
        font.pixelSize: 11
        lineHeight: 12
        lineHeightMode: Text.FixedHeight
        textFormat: Text.PlainText
        text: ByteUtils.formatBytes(root.uploadRate) + "↑\n" + ByteUtils.formatBytes(root.downloadRate) + "↓"
    }

    FileView {
        id: traffic

        path: "/proc/net/dev"
        preload: true
        onLoaded: root.updateRates(traffic.text())
        onLoadFailed: root.resetRates()
    }

    Timer {
        interval: 1000
        running: root.interfaceName !== ""
        repeat: true
        onTriggered: traffic.reload()
    }

    HoverHandler {
        id: networkHover
    }

    HoverPopup {
        anchor.item: root
        implicitWidth: detailsText.implicitWidth + 10
        implicitHeight: detailsText.implicitHeight + 10
        triggerHovered: networkHover.hovered

        Text {
            id: detailsText

            anchors.centerIn: parent
            color: Style.fg
            font.family: Style.fontFamily
            font.pixelSize: Style.fontSize
            text: root.details()
        }
    }
}
