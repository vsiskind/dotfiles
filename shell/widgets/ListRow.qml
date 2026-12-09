// One line in an island menu: icon, name, note on the right.
import QtQuick
import qs

Rectangle {
    id: root
    property string icon
    property string text
    property string note
    property string endIcon
    property bool on: false
    default property alias extra: extras.data
    signal clicked
    width: parent?.width ?? 0
    implicitHeight: 46
    radius: 14
    color: area.containsMouse ? Theme.c : "transparent"
    Behavior on color { ColorAnimation { duration: Theme.t1 } }
    Accessible.role: Accessible.Button
    Accessible.name: text + (note ? ", " + note : "")
    activeFocusOnTab: true
    Keys.onReturnPressed: clicked()
    Keys.onSpacePressed: clicked()
    border { width: activeFocus ? 2 : 0; color: Theme.a }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
    Icon { id: ic; x: 12; anchors.verticalCenter: parent.verticalCenter; name: root.icon; size: 20; color: root.on ? Theme.a : Theme.t }
    Txt { anchors { left: ic.right; leftMargin: 12; right: end.left; rightMargin: 8; verticalCenter: parent.verticalCenter } text: root.text; font.pixelSize: 14; font.weight: root.on ? 500 : 400; color: root.on ? Theme.a : Theme.t }
    Row {
        id: end
        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
        spacing: 8
        Txt { visible: !!root.note; text: root.note; quiet: true; anchors.verticalCenter: parent.verticalCenter }
        Icon { visible: !!root.endIcon; name: root.endIcon; size: 16; color: root.on ? Theme.a : Theme.m; anchors.verticalCenter: parent.verticalCenter }
        Row { id: extras; anchors.verticalCenter: parent.verticalCenter }
    }
}
