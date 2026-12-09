// The strip along the top: logo and workspaces on the left, status on the right. The island sits between them.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.widgets

PanelWindow {
    id: root
    anchors { top: true; left: true; right: true }
    implicitHeight: 40
    exclusiveZone: 40
    color: Config.o.barStyle === "Full" ? Theme.p : "transparent"
    WlrLayershell.namespace: "rice-bar"
    WlrLayershell.layer: WlrLayer.Top
    // Clicks between the pills go through to whatever is behind.
    mask: Region { Region { item: logo } Region { item: spaces } Region { item: status } }

    component Pill: Rectangle {
        y: 8; height: 32; radius: 16
        color: Config.o.barStyle === "Full" ? "transparent" : Theme.p
        Behavior on color { ColorAnimation { duration: Theme.t1 } }
    }

    Pill {
        id: logo
        x: 8; width: 32
        color: logoArea.containsMouse ? Theme.c : Config.o.barStyle === "Full" ? "transparent" : Theme.p
        Accessible.role: Accessible.Button
        Accessible.name: "Open panels"
        Icon { visible: Config.o.logo !== "letter"; anchors.centerIn: parent; anchors.verticalCenterOffset: Config.o.logo === "arch" ? -1 : 0; name: Config.o.logo; size: 18; color: Theme.a }
        Txt { visible: Config.o.logo === "letter"; anchors.centerIn: parent; text: Config.o.letter || "A"; color: Theme.a; font { pixelSize: 15; weight: 600 } }
        MouseArea { id: logoArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Ui.toggleSide("left") }
    }

    Pill {
        id: spaces
        x: 48; width: row.width + 14
        Row {
            id: row
            x: 7
            Repeater {
                model: Desk.workspaceCount
                Item {
                    id: ws
                    required property int index
                    readonly property int modelData: index + 1
                    readonly property bool on: modelData === Desk.current
                    property var tiles: []
                    function update() { const t = Desk.tiles(modelData); if (JSON.stringify(t) !== JSON.stringify(tiles)) tiles = t; }
                    Component.onCompleted: update()
                    Connections { target: Desk; function onTilesRevChanged() { ws.update(); } }
                    width: 34; height: 32
                    Accessible.role: Accessible.Button
                    Accessible.name: "Workspace " + modelData + (tiles.length ? ", " + tiles.length + (tiles.length === 1 ? " window" : " windows") : ", empty")

                    Txt { visible: Config.o.workspaces === "Numbers"; anchors.centerIn: parent; text: ws.modelData; font.weight: 600; color: ws.on ? Theme.a : Theme.m }
                    Rectangle { visible: Config.o.workspaces === "Dots" || (Config.o.workspaces === "Layouts" && !ws.tiles.length); anchors.centerIn: parent; width: 8; height: 8; radius: 4; color: ws.on ? Theme.a : Theme.m; opacity: ws.on ? 1 : .5; Behavior on color { ColorAnimation { duration: Theme.t2 } } Behavior on opacity { NumberAnimation { duration: Theme.t2 } } }
                    // A tiny map of how the windows are split
                    Item {
                        visible: Config.o.workspaces === "Layouts" && ws.tiles.length > 0
                        anchors.centerIn: parent
                        width: 24; height: 14
                        readonly property real x0: ws.tiles.length ? Math.min(...ws.tiles.map(t => t.x)) : 0; readonly property real y0: ws.tiles.length ? Math.min(...ws.tiles.map(t => t.y)) : 0
                        readonly property real x1: ws.tiles.length ? Math.max(...ws.tiles.map(t => t.x + t.w)) : 1; readonly property real y1: ws.tiles.length ? Math.max(...ws.tiles.map(t => t.y + t.h)) : 1
                        id: map
                        Repeater {
                            model: ws.tiles.length
                            Rectangle {
                                required property int index
                                readonly property var modelData: ws.tiles[index] ?? ({ x: 0, y: 0, w: 0, h: 0 })
                                readonly property real sx: map.width / Math.max(.01, map.x1 - map.x0)
                                readonly property real sy: map.height / Math.max(.01, map.y1 - map.y0)
                                x: Math.round((modelData.x - map.x0) * sx) + (modelData.x - map.x0 > .02 ? 1 : 0)
                                y: Math.round((modelData.y - map.y0) * sy) + (modelData.y - map.y0 > .02 ? 1 : 0)
                                width: Math.max(3, Math.round((modelData.x - map.x0 + modelData.w) * sx) - x - (modelData.x + modelData.w < map.x1 - .02 ? 1 : 0))
                                height: Math.max(3, Math.round((modelData.y - map.y0 + modelData.h) * sy) - y - (modelData.y + modelData.h < map.y1 - .02 ? 1 : 0))
                                radius: 3
                                color: ws.on ? Theme.a : Theme.m
                                opacity: ws.on && index === 0 ? 1 : .5
                                Behavior on color { ColorAnimation { duration: Theme.t2 } }
                                Behavior on opacity { NumberAnimation { duration: Theme.t2 } }
                            }
                        }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Desk.workspace(ws.modelData) }
                }
            }
        }
    }

    Pill {
        id: status
        anchors { right: parent.right; rightMargin: 8 }
        width: icons.width + 24
        color: statusArea.containsMouse ? Theme.c : Config.o.barStyle === "Full" ? "transparent" : Theme.p
        Accessible.role: Accessible.Button
        Accessible.name: "Open panels. Battery " + System.charge + "%" + (System.charging ? ", charging" : "") + (System.saver ? ", battery saver on" : "")
        MouseArea { id: statusArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Ui.toggleSide("right") }
        Row {
            id: icons
            x: 12
            height: parent.height
            spacing: 9
            Icon { visible: Config.o.showWifi; anchors.verticalCenter: parent.verticalCenter; name: Net.online ? "wifi" : "wifi_slash"; size: 19 }
            Icon { visible: Config.o.showVolume; anchors.verticalCenter: parent.verticalCenter; name: System.muted || !System.volume ? "speaker_slash_fill" : System.volume < 40 ? "speaker_1_fill" : "speaker_2_fill"; size: 19 }
            Item {
                visible: Config.o.showBattery && System.hasBattery
                anchors.verticalCenter: parent.verticalCenter
                width: 35; height: 15
                Rectangle { id: shell; width: 31; height: 15; radius: 5; color: Qt.alpha(Theme.t, .38) }
                Item { width: 31 * System.charge / 100; height: 15; clip: true; Rectangle { width: 31; height: 15; radius: 5; color: System.charge <= 15 && !System.charging ? Theme.danger : System.saver ? "#f2c230" : Theme.t } }
                Rectangle { x: 32; y: 5; width: 2; height: 5; radius: 1; color: shell.color }
                // Like a Mac: the number, and a small bolt beside it while charging
                Row {
                    anchors.centerIn: shell
                    spacing: 0
                    Txt { visible: Config.o.showPercent; anchors.verticalCenter: parent.verticalCenter; text: System.charge; color: System.charge > 45 ? Theme.p : Theme.t; font { pixelSize: System.charging || System.charge > 99 ? 9 : 10; weight: 700 } }
                    Icon { visible: System.charging; anchors.verticalCenter: parent.verticalCenter; name: "bolt_fill"; size: Config.o.showPercent ? 8 : 11; color: System.charge > 55 ? Theme.p : Theme.t }
                }
            }
            Rectangle { visible: Desk.notes.values.length > 0; anchors.verticalCenter: parent.verticalCenter; width: 7; height: 7; radius: 4; color: Theme.a }
        }
    }
}
