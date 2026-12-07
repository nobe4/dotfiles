import Quickshell
import Quickshell.Io
import QtQuick
import "../.."
import "../../utils"

BarIcon {
    id: root

    readonly property string scriptPath: Quickshell.env("HOME") + "/.config/dotfiles/bin/nix-special"
    property list<string> specialisations: []
    property string switchError: ""

    visible: root.specialisations.length > 1
    text: ""

    HoverHandler {
        id: specialisationHover
    }

    HoverPopup {
        anchor.item: root
        implicitWidth: specialisationColumn.implicitWidth
        implicitHeight: specialisationColumn.implicitHeight
        triggerHovered: specialisationHover.hovered

        Column {
            id: specialisationColumn

            anchors.fill: parent

            Repeater {
                model: root.specialisations

                ActionButton {
                    required property string modelData

                    width: 200
                    height: 36
                    enabled: !switchSpecialisation.running
                    text: modelData
                    textColor: modelData.startsWith("* ") ? Style.green : Style.fg
                    onClicked: {
                        root.switchError = "";
                        switchSpecialisation.command = ["bash", root.scriptPath, modelData.slice(2)];
                        switchSpecialisation.running = true;
                    }
                }
            }

            Text {
                visible: root.switchError !== ""
                width: 200
                color: Style.red
                font.family: Style.fontFamily
                font.pixelSize: Style.fontSize
                text: root.switchError
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
            }
        }
    }

    Process {
        id: listSpecialisations

        command: ["bash", root.scriptPath]
        stdout: StdioCollector {
            onStreamFinished: {
                root.specialisations = text.split("\n").filter(function (line) {
                    return line !== "";
                });
            }
        }
    }

    Process {
        id: switchSpecialisation

        stderr: StdioCollector {
            id: switchError
        }
        onExited: function (exitCode) {
            if (exitCode !== 0)
                root.switchError = switchError.text.trim() || "Specialisation switch failed.";
            if (!listSpecialisations.running)
                listSpecialisations.running = true;
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!listSpecialisations.running && !switchSpecialisation.running)
                listSpecialisations.running = true;
        }
    }
}
