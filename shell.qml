pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

ShellRoot {
    id: root

    property bool bar_show: true
    property int bar_margins: 3
    property int bar_height: 30
    property int bar_radius: 18

    property string screenshot_path: Quickshell.env("HOME") + "/Pictures/Screenshots"

    property var activeTL: ToplevelManager.activeToplevel

    property PwNode sink: Pipewire.defaultAudioSink
    property bool muted: !!sink?.audio?.muted
    property real volume: sink?.audio?.volume ?? 0

    PwObjectTracker {
        objects: [root.sink]
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    GlobalShortcut {
        name: "bar"
        onPressed: root.bar_show = !root.bar_show
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            margins {
                top: root.bar_margins
                left: root.bar_margins
                right: root.bar_margins
            }

            visible: root.bar_show
            implicitHeight: root.bar_height
            color: "transparent"

            Rectangle {
                anchors.fill: parent
                color: Colors.colbg
                radius: root.bar_radius

                RowLayout {

                    anchors {
                        fill: parent
                        leftMargin: 15
                        rightMargin: 15
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignLeft

                        IconImage {
                            source: Quickshell.iconPath("nix-snowflake")
                            implicitSize: 16

                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton) {
                                        Quickshell.execDetached(["rofi", "-show", "drun"])
                                    } else {
                                        Quickshell.execDetached(["rofi", "-show", "run"])
                                    }
                                }
                            }
                        }

                        BodyText {
                            Layout.leftMargin: 5
                            Layout.preferredWidth: 85
                            text: "Workspace"
                        }

                        Repeater {
                            model: 10

                            Row {
                                id: ws

                                required property int index
                                property int wsid: index + 1
                                property bool isActive: Hyprland.focusedWorkspace?.id === (ws.wsid)
                                property bool hasWindows: Hyprland.workspaces.values.some(w => w.id === wsid)

                                Rectangle {
                                    implicitWidth: 22
                                    implicitHeight: 22
                                    color: ws.isActive ? Colors.colsky : (ws.hasWindows ? Colors.colsurface : Colors.colbg)
                                    radius: height / 2

                                    Text {
                                        anchors.centerIn: parent
                                        font.family: "JetBrainsMono Nerd Font Mono"
                                        font.pixelSize: 18
                                        text: ws.isActive ? "󰮯" : ""
                                        color: ws.isActive ? Colors.colbase : (ws.hasWindows ? Colors.colonbg : Colors.coloverlay)

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = "${ws.wsid}" })`)
                                            onWheel: event => {
                                                if (event.angleDelta.y < 0)
                                                    Hyprland.dispatch(`hl.dsp.focus({workspace = "e+1"})`)
                                                else
                                                    (event.angleDelta.y > 0)
                                                Hyprland.dispatch(`hl.dsp.focus({workspace = "e-1"})`)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        BodyText {
                            Layout.leftMargin: 10
                            Layout.preferredWidth: 10
                            text: "|"
                            opacity: 0.5
                        }

                        BodyText {
                            visible: text !== ""
                            text: root.activeTL?.appId || ""
                        }

                        BodyText {
                            text: root.activeTL?.title || Quickshell.env("XDG_CURRENT_DESKTOP")
                            Layout.maximumWidth: 200
                            elide: Text.ElideRight
                        }
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignRight
                        spacing: 10

                        Icon {
                            text: "screenshot_region"

                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton) {
                                        Quickshell.execDetached(["hyprshot", "-m", "region", "-o", root.screenshot_path])
                                    } else {
                                        Quickshell.execDetached(["hyprshot", "-m", "window", "-o", root.screenshot_path])
                                    }
                                }
                            }
                        }

                        Icon {
                            text: "colorize"

                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton) {
                                        Quickshell.execDetached(["hyprpicker", "-a", "-f", "hex"])
                                    } else {
                                        Quickshell.execDetached(["hyprpicker", "-a", "-f", "rgb", "-o", "rgb({0}, {1}, {2})"])
                                    }
                                }
                            }
                        }

                        Icon {
                            text: "terminal"

                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton) {
                                        Quickshell.execDetached(["foot"])
                                    } else {
                                        Quickshell.execDetached(["kitty"])
                                    }
                                }
                            }
                        }

                        BodyText {
                            Layout.leftMargin: 10
                            Layout.preferredWidth: 10
                            text: "|"
                            opacity: 0.5
                        }

                        Icon {
                            text: "calendar_month"
                        }

                        BodyText {
                            Layout.preferredWidth: 150
                            text: Qt.formatDateTime(clock.date, "dddd, dd/MM - HH:mm")
                        }

                        Item {
                            implicitWidth: 50
                            implicitHeight: parent.implicitHeight
                            Layout.leftMargin: 10

                            RowLayout {
                                opacity: root.muted ? 0.7 : 1
                                spacing: 8

                                Icon {
                                    text: root.muted ? "graphic_eq_off" : "graphic_eq"
                                }

                                BodyText {
                                    text: Math.round(Math.max(0, root.volume) * 100)
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton) {
                                        root.sink.audio.muted = !root.sink.audio.muted
                                    } else {
                                        Quickshell.execDetached(["pwvucontrol"])
                                    }
                                }
                                onWheel: wheel => {
                                    const au = root.sink.audio
                                    const step = 0.02
                                    if (wheel.angleDelta.y > 0)
                                        au.volume = Math.min(1, au.volume + step)
                                    else
                                        au.volume = Math.max(0, au.volume - step)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
