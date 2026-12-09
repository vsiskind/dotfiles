// A pill-shaped text button. `on` fills it with the accent color.
import QtQuick
import qs

Rectangle {
    id: root
    property alias text: label.text
    property string icon
    property bool on: true
    property color base: Theme.c
    signal clicked
    implicitHeight: 36
    implicitWidth: row.implicitWidth + 28
    radius: height / 2
    color: on ? Theme.a : area.containsMouse ? Theme.c2 : base
    Behavior on color { ColorAnimation { duration: Theme.t1 } }
    Accessible.role: Accessible.Button
    Accessible.name: text
    activeFocusOnTab: true
    Keys.onReturnPressed: clicked()
    Keys.onSpacePressed: clicked()
    border { width: activeFocus ? 2 : 0; color: on ? Theme.t : Theme.a }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Icon { visible: !!root.icon; name: root.icon; size: 17; color: root.on ? Theme.o : Theme.t; anchors.verticalCenter: parent.verticalCenter }
        Txt { id: label; color: root.on ? Theme.o : Theme.t; font.weight: root.on ? 600 : 400; anchors.verticalCenter: parent.verticalCenter }
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
