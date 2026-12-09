import QtQuick
import Quickshell
import qs
import qs.services
import qs.widgets

Grid {
    id: root
    columns: 2
    spacing: 8
    // id: [icon, name, note, on, action, island menu]
    readonly property var all: ({
        wifi: ["wifi", "Wi-Fi", Net.wifiNote, Net.managed ? Net.wifi : Net.iwdUp, () => Net.managed ? Net.setWifi(!Net.wifi) : Net.openTool(), "wifi"],
        bluetooth: ["bluetooth", "Bluetooth", Net.btNote, Net.bt, () => Net.setBt(!Net.bt), "bluetooth"],
        quiet: ["moon_fill", "Quiet", Config.o.quiet ? "On" : "Off", Config.o.quiet, () => Config.flip("quiet"), ""],
        saver: ["battery_25", "Battery saver", System.saver ? "On" : "Off", System.saver, () => System.setSaver(!System.saver), ""],
        night: ["sunset_fill", "Night light", System.night ? "On" : "Off", System.night, () => System.night = !System.night, ""],
        wallpaper: ["photo_fill", "Wallpaper", "Change", false, () => Ui.togglePop("wallpaper", false), ""],
        screenshot: ["camera_viewfinder", "Screenshot", "Capture", false, () => Ui.capture(), ""],
        keyboard: ["globe", "Keyboard", Desk.layoutShort, false, () => Desk.nextLayout(), ""],
        microphone: ["mic_fill", "Microphone", System.micOn ? "On" : "Off", System.micOn, () => System.toggleMic(), ""],
        airplane: ["airplane", "Airplane mode", Net.airplane ? "On" : "Off", Net.airplane, () => Net.setAirplane(!Net.airplane), ""],
        awake: ["eye_fill", "Stay awake", System.awake ? "On" : "Off", System.awake, () => System.awake = !System.awake, ""],
        record: ["videocam_fill", "Record", "Screen", false, () => { Config.o.capType = "Video"; Ui.capture(); }, ""],
        clipboard: ["doc_on_clipboard_fill", "Clipboard", "History", false, () => Ui.togglePop("search", true), ""],
        lock: ["lock_fill", "Lock", "Now", false, () => Ui.lock(), ""],
        updates: ["arrow_down_circle_fill", "Updates", Software.updates.length ? Software.updates.length + " ready" : "Up to date", Software.updates.length > 0, () => Ui.openSettings("Software"), ""]
    })
    Repeater {
        model: Config.o.tiles.filter(k => root.all[k])
        Rectangle {
            id: tile
            required property string modelData
            readonly property var d: root.all[modelData]
            readonly property bool on: d[3]
            readonly property color ink: on ? Theme.o : Theme.t
            width: (root.width - 8) / 2; height: 62; radius: Theme.cardRadius
            color: on ? Theme.a : main.containsMouse ? Theme.c2 : Theme.c
            Behavior on color { ColorAnimation { duration: Theme.t1 } }
            Accessible.role: Accessible.Button
            Accessible.name: d[1] + ", " + d[2]
            activeFocusOnTab: true
            Keys.onReturnPressed: d[4]()
            Keys.onSpacePressed: d[4]()
            border { width: activeFocus ? 2 : 0; color: Theme.t }
            MouseArea { id: main; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tile.d[4]() }
            Icon { id: ic; x: 14; anchors.verticalCenter: parent.verticalCenter; name: tile.d[0]; size: 21; color: tile.ink }
            Column {
                anchors { left: ic.right; leftMargin: 11; right: parent.right; rightMargin: tile.d[5] ? 34 : 8; verticalCenter: parent.verticalCenter }
                Txt { width: parent.width; text: tile.d[1]; color: tile.ink; font.weight: 600 }
                Txt { width: parent.width; text: tile.d[2]; color: tile.on ? Theme.o : Theme.m; font.pixelSize: 12 }
            }
            Item {
                visible: !!tile.d[5]
                anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
                width: 34
                Accessible.role: Accessible.Button
                Accessible.name: tile.d[1] + " options"
                Icon { anchors.centerIn: parent; name: "chevron_right"; size: 13; color: tile.ink; opacity: more.containsMouse ? 1 : .75 }
                MouseArea { id: more; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Ui.toggleIsland(tile.d[5]) }
            }
        }
    }
}
