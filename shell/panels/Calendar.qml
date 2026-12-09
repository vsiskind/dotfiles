import QtQuick
import Quickshell
import qs
import qs.widgets

Rectangle {
    id: root
    property int offset: 0
    readonly property date today: clock.date
    readonly property date month: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    readonly property int lead: month.getDay()
    readonly property int days: new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate()
    implicitHeight: 14 + 24 + 8 + 28 * (1 + Math.ceil((lead + days) / 7)) + 14
    radius: Theme.cardRadius
    color: Theme.c
    SystemClock { id: clock; precision: SystemClock.Hours }
    Txt { x: 14; y: 14; height: 24; verticalAlignment: Text.AlignVCenter; text: Qt.formatDate(root.month, root.month.getFullYear() === root.today.getFullYear() ? "MMMM" : "MMMM yyyy"); font { pixelSize: 15; weight: 600 } }
    Row {
        anchors { right: parent.right; rightMargin: 10 }
        y: 12
        IconButton { width: 28; height: 28; base: "transparent"; icon: "chevron_left"; iconSize: 13; label: "Previous month"; onClicked: root.offset-- }
        IconButton { width: 28; height: 28; base: "transparent"; icon: "chevron_right"; iconSize: 13; label: "Next month"; onClicked: root.offset++ }
    }
    Grid {
        x: 14; y: 46
        columns: 7
        Repeater {
            model: 7 + root.lead + root.days
            Item {
                required property int index
                readonly property int day: index - 6 - root.lead
                readonly property bool now: root.offset === 0 && day === root.today.getDate()
                width: (root.width - 28) / 7; height: 28
                Rectangle { visible: parent.now; anchors.centerIn: parent; width: 28; height: 28; radius: 14; color: Theme.a }
                Txt { anchors.centerIn: parent; text: parent.index < 7 ? "SMTWTFS"[parent.index] : parent.day > 0 ? parent.day : ""; quiet: parent.index < 7; color: parent.now ? Theme.o : quiet ? Theme.m : Theme.t; font { pixelSize: 12; weight: parent.now ? 600 : 400; features: ({ tnum: 1 }) } }
            }
        }
    }
}
