import QtQuick
import qs
import qs.services
import qs.widgets

Column {
    id: root
    width: parent?.width ?? 0
    property bool all: false
    readonly property int n: Software.updates.length
    Item {
        width: root.width; height: 60
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Txt { text: Software.checking ? "Checking…" : Software.doing || (root.n ? root.n + (root.n === 1 ? " update ready" : " updates ready") : "Up to date"); font { pixelSize: 15; weight: 600 } }
            Txt { visible: !isNaN(Software.checked); text: "Checked at " + Qt.formatTime(Software.checked, "h:mm"); quiet: true; font.pixelSize: 13 }
        }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 8
            Btn { implicitHeight: 34; on: false; base: Theme.c2; text: "Check now"; onClicked: Software.check() }
            Btn { visible: root.n > 0; implicitHeight: 34; text: Software.busy ? "Working…" : "Update all"; onClicked: if (!Software.busy) Software.updateAll() }
        }
    }
    Repeater {
        model: root.all ? Software.updates : Software.updates.slice(0, 5)
        Item {
            required property var modelData
            width: root.width; height: 40
            Rectangle { width: parent.width; height: 1; color: Theme.line }
            Txt { anchors.verticalCenter: parent.verticalCenter; text: modelData.name; font.pixelSize: 14 }
            Txt { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: modelData.from + "  →  " + modelData.to; quiet: true; font { pixelSize: 13; features: ({ tnum: 1 }) } }
        }
    }
    Item {
        visible: root.n > 5
        width: root.width; height: 44
        Btn { anchors.verticalCenter: parent.verticalCenter; implicitHeight: 32; on: false; base: Theme.c2; text: root.all ? "Show fewer" : "Show all " + root.n; onClicked: root.all = !root.all }
    }
    Txt { width: root.width; bottomPadding: 14; wrapMode: Text.WordWrap; text: "Updating opens a terminal, where you type your password."; quiet: true; font.pixelSize: 13 }
}
