import QtQuick
import qs
import qs.widgets

Item {
    id: root
    property var row
    property bool first
    property bool waiting
    signal ask
    readonly property string key: row[1]
    implicitHeight: 52
    Rectangle { visible: !root.first; width: parent.width; height: 1; color: Theme.line }
    Txt { anchors { left: parent.left; right: ctl.left; rightMargin: 12; verticalCenter: parent.verticalCenter } text: root.row[2]; font.pixelSize: 14 }
    Loader {
        id: ctl
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        sourceComponent: ({ tog: tog, seg: seg, sl: sl, key: key, fix: fix })[root.row[0]]
    }
    Component { id: tog; Toggle { on: Config.o[root.key]; label: root.row[2]; onToggled: Config.flip(root.key) } }
    Component { id: seg; Segmented { options: root.row[3]; value: Config.o[root.key]; onPicked: v => Config.set(root.key, v) } }
    Component {
        id: sl
        Row {
            spacing: 12
            Slide { from: root.row[3]; to: root.row[4]; value: Config.o[root.key]; label: root.row[2]; onMoved: v => Config.set(root.key, Math.round(v)) }
            Txt { width: 66; anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignRight; text: Config.o[root.key] + root.row[5]; font { pixelSize: 14; features: ({ tnum: 1 }) } }
        }
    }
    Component { id: fix; Txt { text: root.row[3]; quiet: true; font.pixelSize: 14 } }
    Component { id: key; Btn { implicitHeight: 34; radius: 12; on: root.waiting; base: Theme.c2; text: root.waiting ? "Press a letter" : (root.key === "keyPick" ? "Super + Shift + " : "Super + ") + Config.o[root.key]; onClicked: root.ask() } }
}
