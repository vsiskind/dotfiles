import QtQuick
import qs

Rectangle {
    id: root
    property var options: []
    property string value
    property color base: Theme.p
    signal picked(string option)
    implicitWidth: row.implicitWidth + 6; implicitHeight: 36
    radius: 16
    color: base
    Row {
        id: row
        x: 3; y: 3
        Repeater {
            model: root.options
            Rectangle {
                id: seg
                required property string modelData
                readonly property bool on: modelData === root.value
                width: t.implicitWidth + 26; height: 30; radius: 13
                color: on ? Theme.c2 : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.t1 } }
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData
                Accessible.checked: on
                activeFocusOnTab: true
                Keys.onSpacePressed: root.picked(modelData)
                Keys.onReturnPressed: root.picked(modelData)
                border { width: seg.activeFocus ? 2 : 0; color: Theme.a }
                Txt { id: t; anchors.centerIn: parent; text: seg.modelData; color: seg.on ? Theme.t : Theme.m }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.picked(seg.modelData) }
            }
        }
    }
}
