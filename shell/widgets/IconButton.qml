import QtQuick
import qs

Rectangle {
    id: root
    property alias icon: glyph.name
    property alias iconSize: glyph.size
    property color tint: Theme.t
    property color base: Theme.c
    property color over: Theme.c2
    property string label
    signal clicked
    implicitWidth: 36; implicitHeight: 36
    radius: height / 2
    color: area.containsMouse ? over : base
    Behavior on color { ColorAnimation { duration: Theme.t1 } }
    Accessible.role: Accessible.Button
    Accessible.name: label
    activeFocusOnTab: true
    Keys.onReturnPressed: clicked()
    Keys.onSpacePressed: clicked()
    border { width: activeFocus ? 2 : 0; color: Theme.a }
    Icon { id: glyph; anchors.centerIn: parent; size: 18; color: root.tint }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
