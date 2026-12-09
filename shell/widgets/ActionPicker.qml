// Choose what a shortcut or gesture does: an app, an action or a command.
import QtQuick
import qs
import qs.services
import qs.widgets

Column {
    id: root
    property string title
    property string kind: "App"
    property var extra: ({})        // more actions, shown first
    property bool removable: false
    signal picked(string kind, string value)
    signal removed
    signal cancelled
    readonly property var names: ({
        search: "Search", side: "Panels", dockOpen: "Dock", clip: "Clipboard history", music: "Music", shot: "Screenshot", power: "Power menu", wifi: "Wi-Fi", bluetooth: "Bluetooth", sound: "Sound", lang: "Switch language", settings: "Settings", pick: "Wallpaper", lock: "Lock",
        volumeUp: "Volume up", volumeDown: "Volume down", mute: "Mute", micMute: "Microphone on or off", brightnessUp: "Brightness up", brightnessDown: "Brightness down", playPause: "Play or pause", nextSong: "Next song", previousSong: "Previous song",
        "win:close": "Close window", "win:fullscreen": "Full screen", "win:float": "Float window", "win:next": "Next window", "win:wsnext": "Next workspace", "win:wsprev": "Previous workspace", "win:tabnext": "Next tab", "win:tabprev": "Previous tab"
    })
    readonly property var actions: Object.assign({}, extra, names)
    function describe(kind, value) { return kind === "app" ? "Open " + (Desk.app(value)?.name ?? value) : kind === "do" ? actions[value] ?? value : value; }

    spacing: 10
    Item {
        width: parent.width; height: 40
        Txt { anchors.verticalCenter: parent.verticalCenter; text: root.title; font { pixelSize: 16; weight: 600 } }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 8
            Segmented { options: ["App", "Action", "Command"]; value: root.kind; onPicked: v => root.kind = v }
            Btn { visible: root.removable; on: false; base: Theme.c2; text: "Turn off"; onClicked: root.removed() }
            Btn { on: false; base: Theme.c2; text: "Cancel"; onClicked: root.cancelled() }
        }
    }
    Flow {
        visible: root.kind === "App"
        width: parent.width
        spacing: 8
        Repeater { model: root.visible && root.kind === "App" ? Desk.apps : []; Btn { required property var modelData; on: false; base: Theme.c2; text: modelData.name; onClicked: root.picked("app", modelData.id) } }
    }
    Flow {
        visible: root.kind === "Action"
        width: parent.width
        spacing: 8
        Repeater { model: root.visible && root.kind === "Action" ? Object.keys(root.actions) : []; Btn { required property string modelData; on: false; base: Theme.c2; text: root.actions[modelData]; onClicked: root.picked("do", modelData) } }
    }
    Row {
        visible: root.kind === "Command"
        spacing: 8
        Field { id: cmd; width: root.width - ok.width - 8; placeholder: "Command to run, such as: alacritty -e htop"; onAccepted: ok.clicked() }
        Btn { id: ok; text: "Save"; onClicked: if (cmd.text.trim()) { root.picked("run", cmd.text.trim()); cmd.text = ""; } }
    }
}
