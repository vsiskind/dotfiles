// A slider. `thick` is the panel style (filled block with an icon inside); otherwise a thin line with a knob.
import QtQuick
import qs

Item {
    id: root
    property real from: 0
    property real to: 100
    property real value
    property bool thick: false
    property string icon
    property string label
    property color track: thick ? Theme.c : Theme.c2
    signal moved(real v)
    readonly property real pos: to > from ? Math.max(0, Math.min(1, (value - from) / (to - from))) : 0
    implicitHeight: thick ? 50 : 20
    implicitWidth: 210
    Accessible.role: Accessible.Slider
    Accessible.name: label
    activeFocusOnTab: true
    Keys.onLeftPressed: step(-1)
    Keys.onRightPressed: step(1)
    function step(d) { moved(Math.max(from, Math.min(to, value + d * Math.max(1, Math.round((to - from) / 40))))); }

    Rectangle {
        id: bar
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width; height: root.thick ? parent.height : 6
        radius: root.thick ? Theme.cardRadius : 3
        color: root.track
        border { width: root.activeFocus && root.thick ? 2 : 0; color: Theme.t }
        // Clipped so the fill keeps a straight edge inside the rounded block
        Item {
            width: parent.width * root.pos; height: parent.height; clip: true
            Rectangle { width: bar.width; height: bar.height; radius: bar.radius; color: Theme.a }
        }
    }
    Icon { visible: root.thick; x: 14; anchors.verticalCenter: parent.verticalCenter; name: root.icon; size: 20; color: root.pos > .12 ? Theme.o : Theme.t }
    Rectangle {
        visible: !root.thick
        x: root.pos * (parent.width - width); anchors.verticalCenter: parent.verticalCenter
        width: 16; height: 16; radius: 8; color: Theme.a
        border { width: root.activeFocus ? 2 : 0; color: Theme.t }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function go(x) { root.moved(root.from + Math.max(0, Math.min(1, x / width)) * (root.to - root.from)); }
        onPressed: e => go(e.x)
        onPositionChanged: e => { if (pressed) go(e.x); }
        onWheel: e => root.step(e.angleDelta.y > 0 ? 1 : -1)
    }
}
