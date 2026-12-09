import QtQuick
import qs

Rectangle {
    id: root
    property bool on
    property string label
    signal toggled
    implicitWidth: 48; implicitHeight: 28
    radius: 14
    color: on ? Theme.a : Theme.c2
    Behavior on color { ColorAnimation { duration: Theme.t2 } }
    Accessible.role: Accessible.CheckBox
    Accessible.name: label
    Accessible.checked: on
    activeFocusOnTab: true
    Keys.onSpacePressed: toggled()
    Keys.onReturnPressed: toggled()
    border { width: activeFocus ? 2 : 0; color: Theme.t }
    Rectangle {
        x: root.on ? 24 : 4; y: 4; width: 20; height: 20; radius: 10
        color: root.on ? Theme.o : Theme.m
        Behavior on x { NumberAnimation { duration: Theme.t2; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease } }
    }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggled() }
}
