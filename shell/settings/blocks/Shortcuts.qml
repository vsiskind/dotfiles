// Your own keyboard shortcuts: press any keys, then choose an app, an action or a command.
// Each one is saved as "KEYS|LABEL|KIND|VALUE", for example "CTRL + ALT + code:28|Ctrl + Alt + T|app|foot".
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.services
import qs.widgets

Column {
    id: root
    width: parent?.width ?? 0
    property string step: ""        // "" keys what
    property string keys: ""
    property string label: ""
    property string kind: "App"
    property string note: ""
    property var taken: []          // shortcuts Hyprland already has

    readonly property var actions: ({
        search: "Search", side: "Panels", clip: "Clipboard history", music: "Music", shot: "Screenshot", power: "Power menu", wifi: "Wi-Fi", bluetooth: "Bluetooth", sound: "Sound", lang: "Switch language", settings: "Settings", pick: "Wallpaper", lock: "Lock",
        volumeUp: "Volume up", volumeDown: "Volume down", mute: "Mute", micMute: "Microphone on or off", brightnessUp: "Brightness up", brightnessDown: "Brightness down", playPause: "Play or pause", nextSong: "Next song", previousSong: "Previous song",
        "win:close": "Close window", "win:fullscreen": "Full screen", "win:float": "Float window", "win:next": "Next window", "win:wsnext": "Next workspace", "win:wsprev": "Previous workspace"
    })
    function parts(s) { const p = s.split("|"); return { keys: p[0], label: p[1] ?? "", kind: p[2] ?? "", value: p.slice(3).join("|") }; }
    function describe(b) { return b.kind === "app" ? "Open " + (Desk.app(b.value)?.name ?? b.value) : b.kind === "do" ? actions[b.value] ?? b.value : b.value; }
    function begin() { note = ""; keys = label = ""; step = "keys"; known.running = true; catcher.forceActiveFocus(); }
    function save(k, value) {
        Config.o.binds = [...Config.o.binds, [keys, label.replace(/\|/g, ""), k, value].join("|")];
        step = ""; note = "";
    }
    function remove(i) { const l = [...Config.o.binds]; l.splice(i, 1); Config.o.binds = l; }

    Process {
        id: known
        command: ["hyprctl", "-j", "binds"]
        stdout: StdioCollector { onStreamFinished: { try { root.taken = JSON.parse(text); } catch (e) { root.taken = []; } } }
    }
    // While recording, Hyprland passes every key to this window instead of acting on it.
    ShortcutInhibitor { window: root.QsWindow.window; enabled: root.step === "keys" }

    Repeater {
        model: Config.o.binds
        Item {
            id: row
            required property string modelData
            required property int index
            readonly property var b: root.parts(modelData)
            width: root.width; height: 52
            Rectangle { visible: row.index > 0; width: parent.width; height: 1; color: Theme.line }
            Txt { anchors { left: parent.left; right: combo.left; rightMargin: 12; verticalCenter: parent.verticalCenter } text: root.describe(row.b); font.pixelSize: 14 }
            Rectangle {
                id: combo
                anchors { right: del.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                width: comboText.implicitWidth + 28; height: 34; radius: 12; color: Theme.c2
                Txt { id: comboText; anchors.centerIn: parent; text: row.b.label }
            }
            IconButton { id: del; anchors { right: parent.right; verticalCenter: parent.verticalCenter } width: 32; height: 32; base: Theme.c2; over: Theme.p; icon: "xmark"; iconSize: 13; label: "Remove " + row.b.label; onClicked: root.remove(row.index) }
        }
    }

    Item { width: 1; height: 8 }
    Btn { visible: root.step === ""; on: false; base: Theme.c2; icon: "plus"; text: "Add a shortcut"; onClicked: root.begin() }

    // Step 1: the keys
    Item {
        visible: root.step === "keys"
        width: parent.width; height: 44
        FocusScope {
            id: catcher
            anchors.fill: parent
            readonly property var named: ({
                [Qt.Key_Return]: "Enter", [Qt.Key_Enter]: "Enter", [Qt.Key_Space]: "Space", [Qt.Key_Tab]: "Tab", [Qt.Key_Backtab]: "Tab", [Qt.Key_Backspace]: "Backspace", [Qt.Key_Delete]: "Delete", [Qt.Key_Left]: "Left", [Qt.Key_Right]: "Right", [Qt.Key_Up]: "Up", [Qt.Key_Down]: "Down",
                [Qt.Key_Home]: "Home", [Qt.Key_End]: "End", [Qt.Key_PageUp]: "Page Up", [Qt.Key_PageDown]: "Page Down", [Qt.Key_Print]: "Print", [Qt.Key_Back]: "Back key", [Qt.Key_Forward]: "Forward key", [Qt.Key_Refresh]: "Refresh key", [Qt.Key_VolumeUp]: "Volume up key", [Qt.Key_VolumeDown]: "Volume down key", [Qt.Key_VolumeMute]: "Mute key", [Qt.Key_MonBrightnessUp]: "Brightness up key", [Qt.Key_MonBrightnessDown]: "Brightness down key"
            })
            Keys.onPressed: e => {
                e.accepted = true;
                if ([Qt.Key_Control, Qt.Key_Shift, Qt.Key_Alt, Qt.Key_AltGr, Qt.Key_Meta, Qt.Key_Super_L, Qt.Key_Super_R, Qt.Key_CapsLock].includes(e.key)) return;
                const ctrl = e.modifiers & Qt.ControlModifier, alt = e.modifiers & Qt.AltModifier, shift = e.modifiers & Qt.ShiftModifier, sup = e.modifiers & Qt.MetaModifier;
                if (e.key === Qt.Key_Escape && !ctrl && !alt && !shift && !sup) { root.step = ""; return; }
                const fn = e.key >= Qt.Key_F1 && e.key <= Qt.Key_F35, special = fn || (named[e.key] ?? "").endsWith("key") || e.key === Qt.Key_Print;
                // Without this rule you could take away the letter A from typing.
                if (!special && !ctrl && !alt && !sup) { root.note = "Add Ctrl, Alt or Super, so normal typing still works."; return; }
                // The code names the physical key, so it works in every keyboard language.
                const code = e.nativeScanCode;
                if (!code) { root.note = "That key can't be used."; return; }
                const name = fn ? "F" + (e.key - Qt.Key_F1 + 1) : named[e.key] ?? (e.key > 32 && e.key < 256 ? String.fromCharCode(e.key) : "Key " + code);
                const mask = (shift ? 1 : 0) + (ctrl ? 4 : 0) + (alt ? 8 : 0) + (sup ? 64 : 0);
                const sym = ({ Enter: "RETURN", Backspace: "BACKSPACE", Left: "LEFT", Right: "RIGHT", Up: "UP", Down: "DOWN", Space: "SPACE", Tab: "TAB" })[name] ?? name.toUpperCase();
                const keys = [sup && "SUPER", ctrl && "CTRL", alt && "ALT", shift && "SHIFT", "code:" + code].filter(Boolean).join(" + ");
                const label = [sup && "Super", ctrl && "Ctrl", alt && "Alt", shift && "Shift", name].filter(Boolean).join(" + ");
                if (root.taken.some(b => b.modmask === mask && (b.keycode === code || (b.key ?? "").toUpperCase() === sym)) || Config.o.binds.some(b => root.parts(b).keys === keys)) { root.note = label + " is already used. Try other keys."; return; }
                root.keys = keys; root.label = label; root.note = ""; root.step = "what";
            }
            Txt { anchors.verticalCenter: parent.verticalCenter; text: "Press the keys you want, or Escape to cancel"; color: Theme.a; font { pixelSize: 14; weight: 500 } }
            onActiveFocusChanged: if (!activeFocus && root.step === "keys") root.step = ""
        }
    }

    // Step 2: what it does
    Column {
        visible: root.step === "what"
        width: parent.width
        spacing: 10
        Item {
            width: parent.width; height: 40
            Txt { anchors.verticalCenter: parent.verticalCenter; text: root.label; font { pixelSize: 16; weight: 600 } }
            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 8
                Segmented { options: ["App", "Action", "Command"]; value: root.kind; onPicked: v => root.kind = v }
                Btn { on: false; base: Theme.c2; text: "Cancel"; onClicked: root.step = "" }
            }
        }
        Flow {
            visible: root.kind === "App"
            width: parent.width
            spacing: 8
            Repeater { model: root.step === "what" && root.kind === "App" ? Desk.apps : []; Btn { required property var modelData; on: false; base: Theme.c2; text: modelData.name; onClicked: root.save("app", modelData.id) } }
        }
        Flow {
            visible: root.kind === "Action"
            width: parent.width
            spacing: 8
            Repeater { model: root.step === "what" && root.kind === "Action" ? Object.keys(root.actions) : []; Btn { required property string modelData; on: false; base: Theme.c2; text: root.actions[modelData]; onClicked: root.save("do", modelData) } }
        }
        Row {
            visible: root.kind === "Command"
            spacing: 8
            Field { id: cmd; width: root.width - ok.width - 8; placeholder: "Command to run, such as: foot htop"; onAccepted: ok.clicked() }
            Btn { id: ok; text: "Save"; onClicked: if (cmd.text.trim()) { root.save("run", cmd.text.trim()); cmd.text = ""; } }
        }
    }
    Txt { visible: !!root.note; topPadding: 8; text: root.note; color: Theme.a; font.pixelSize: 14 }
    Item { width: 1; height: 10 }
}
