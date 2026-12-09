// What each trackpad swipe and pinch does. Each is saved as "FINGERS DIRECTION|KIND|VALUE", for example "3 down|do|side".
import QtQuick
import qs
import qs.widgets

Column {
    id: root
    width: parent?.width ?? 0
    property string arg: "3"        // how many fingers
    property string editing: ""
    readonly property var moves: [["left", "Swipe left"], ["right", "Swipe right"], ["up", "Swipe up"], ["down", "Swipe down"], ["pinchin", "Pinch in"], ["pinchout", "Pinch out"]]

    function find(list, dir) {
        const s = list.find(g => g.startsWith(arg + " " + dir + "|"));
        if (!s) return null;
        const p = s.split("|");
        return { kind: p[1] ?? "", value: p.slice(2).join("|") };
    }
    function save(dir, kind, value) {
        const slide = kind === "do" && value === "slide", drop = [dir];
        // Sliding between workspaces needs both directions, so left and right change together.
        if (slide || find(Config.o.gestures, dir)?.value === "slide") drop.push(dir === "left" ? "right" : "left");
        const list = Config.o.gestures.filter(g => !drop.some(d => g.startsWith(arg + " " + d + "|")));
        if (kind) for (const d of slide ? drop : [dir]) list.push([arg + " " + d, kind, value].join("|"));
        editing = "";
        Config.o.gestures = list;
    }

    Repeater {
        model: root.moves
        Column {
            id: row
            required property var modelData
            required property int index
            readonly property string dir: modelData[0]
            readonly property var now: root.find(Config.o.gestures, dir)
            readonly property bool open: root.editing === dir
            width: root.width
            Rectangle { visible: row.index > 0; width: parent.width; height: 1; color: Theme.line }
            Item {
                visible: !row.open
                width: parent.width; height: 52
                Txt { anchors.verticalCenter: parent.verticalCenter; text: row.modelData[1]; font.pixelSize: 14 }
                Btn {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    implicitHeight: 34; radius: 12; on: false; base: Theme.c2
                    text: row.now ? act.describe(row.now.kind, row.now.value).slice(0, 40) : "Nothing"
                    onClicked: { act.kind = "Action"; root.editing = row.dir; }
                }
            }
            ActionPicker {
                id: act
                visible: row.open
                width: parent.width
                topPadding: 6; bottomPadding: 14
                title: row.modelData[1]
                extra: row.index < 2 ? ({ slide: "Slide between workspaces" }) : ({})
                removable: !!row.now
                onPicked: (kind, value) => root.save(row.dir, kind, value)
                onRemoved: root.save(row.dir, "", "")
                onCancelled: root.editing = ""
            }
        }
    }
}
