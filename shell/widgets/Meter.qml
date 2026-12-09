import QtQuick
import qs

Rectangle {
    id: root
    property real value
    implicitHeight: 6
    radius: height / 2
    color: Theme.c2
    Rectangle { width: Math.max(root.height, root.width * Math.max(0, Math.min(1, root.value))); height: root.height; radius: root.radius; color: Theme.a; Behavior on width { NumberAnimation { duration: Theme.t2 } } }
}
