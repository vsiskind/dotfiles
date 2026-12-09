// Reorder, remove and add things: panel cards, quick buttons, dock apps or keyboard languages.
import QtQuick
import qs
import qs.services
import qs.widgets

Column {
    id: root
    property string arg
    width: parent?.width ?? 0
    readonly property bool panel: arg === "left" || arg === "right"
    readonly property var cards: ({ head: "Battery and power", tiles: "Quick buttons", sliders: "Brightness and volume", stats: "System usage", notes: "Notifications", timer: "Timer", calendar: "Calendar", clock: "Large clock", note: "Quick note" })
    readonly property var tileNames: ({ wifi: "Wi-Fi", bluetooth: "Bluetooth", quiet: "Quiet", saver: "Battery saver", night: "Night light", wallpaper: "Wallpaper", screenshot: "Screenshot", keyboard: "Keyboard language", microphone: "Microphone", airplane: "Airplane mode", awake: "Stay awake", record: "Record", clipboard: "Clipboard", lock: "Lock", updates: "Updates" })
    readonly property var items: Config.o[arg] ?? []
    readonly property int least: arg === "layouts" ? 1 : 0
    property bool adding: false
    readonly property var available: panel ? Object.keys(cards).filter(k => !Config.o.left.includes(k) && !Config.o.right.includes(k))
        : arg === "tiles" ? Object.keys(tileNames).filter(k => !items.includes(k))
        : arg === "layouts" ? Object.keys(Desk.layoutNames).filter(k => !items.includes(k))
        : ["rice-settings", ...Desk.apps.map(a => a.id)].filter(k => !items.includes(k))
    function label(k) { return (panel ? cards[k] : arg === "tiles" ? tileNames[k] : arg === "layouts" ? Desk.layoutNames[k] : Desk.app(k)?.name) ?? k; }
    function move(i, d) { const l = [...items]; [l[i], l[i + d]] = [l[i + d], l[i]]; Config.set(arg, l); }
    function remove(i) { const l = [...items]; l.splice(i, 1); Config.set(arg, l); }
    function swap(i) { const o = arg === "left" ? "right" : "left", k = items[i]; remove(i); Config.set(o, [...Config.o[o], k]); }
    function add(k) { Config.set(arg, [...items, k]); adding = false; }

    Repeater {
        model: root.items
        Item {
            id: row
            required property string modelData
            required property int index
            width: root.width; height: 52
            Rectangle { visible: row.index > 0; width: parent.width; height: 1; color: Theme.line }
            Txt { anchors.verticalCenter: parent.verticalCenter; text: root.label(row.modelData); font.pixelSize: 14 }
            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 8
                IconButton { visible: row.index > 0; width: 32; height: 32; base: Theme.c2; over: Theme.p; icon: "chevron_up"; iconSize: 14; label: "Move up"; onClicked: root.move(row.index, -1) }
                IconButton { visible: row.index < root.items.length - 1; width: 32; height: 32; base: Theme.c2; over: Theme.p; icon: "chevron_down"; iconSize: 14; label: "Move down"; onClicked: root.move(row.index, 1) }
                IconButton { visible: root.panel; width: 32; height: 32; base: Theme.c2; over: Theme.p; icon: "arrow_left_right"; iconSize: 14; label: "Move to the other panel"; onClicked: root.swap(row.index) }
                IconButton { visible: root.items.length > root.least; width: 32; height: 32; base: Theme.c2; over: Theme.p; icon: "xmark"; iconSize: 13; label: "Remove"; onClicked: root.remove(row.index) }
            }
        }
    }
    Item { width: 1; height: 8 }
    Btn { visible: !root.adding && root.available.length > 0; on: false; base: Theme.c2; icon: "plus"; text: "Add"; onClicked: root.adding = true }
    Flow {
        visible: root.adding
        width: root.width
        spacing: 8
        Repeater { model: root.adding ? root.available : []; Btn { required property string modelData; on: false; base: Theme.c2; text: root.label(modelData); onClicked: root.add(modelData) } }
        Btn { text: "Cancel"; onClicked: root.adding = false }
    }
    Item { width: 1; height: 10 }
}
