// Choosing what to capture: drag an area, or click a window.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.widgets

PanelWindow {
    id: root
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "rice-capture"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    Component.onCompleted: { Capture.screen = root.screen; Capture.setArea(Capture.area.x, Capture.area.y, Capture.area.width, Capture.area.height); }

    readonly property bool area: Config.o.capMode === "Area"
    readonly property rect r: area ? Capture.area : hit
    property rect hit: Qt.rect(0, 0, 0, 0)
    readonly property color shade: Qt.rgba(0, 0, 0, .55)

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Ui.closeAll()
        Keys.onReturnPressed: if (root.area) Capture.start(Capture.area)
        Rectangle { color: root.shade; width: parent.width; height: root.r.y }
        Rectangle { color: root.shade; y: root.r.y + root.r.height; width: parent.width; height: parent.height - y }
        Rectangle { color: root.shade; y: root.r.y; width: root.r.x; height: root.r.height }
        Rectangle { color: root.shade; x: root.r.x + root.r.width; y: root.r.y; width: parent.width - x; height: root.r.height }
        Rectangle { visible: root.r.width > 0; x: root.r.x - 2; y: root.r.y - 2; width: root.r.width + 4; height: root.r.height + 4; color: "transparent"; border { width: 2; color: Theme.a } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.area ? grip ? (grip === "move" ? Qt.SizeAllCursor : grip === "nw" || grip === "se" ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor) : Qt.CrossCursor : Qt.PointingHandCursor
        property string grip: ""
        property string drag: ""
        property point from
        property rect start
        function at(x, y) {
            const a = Capture.area, near = (px, py) => Math.abs(x - px) < 16 && Math.abs(y - py) < 16;
            return near(a.x, a.y) ? "nw" : near(a.x + a.width, a.y) ? "ne" : near(a.x, a.y + a.height) ? "sw" : near(a.x + a.width, a.y + a.height) ? "se" : x > a.x && x < a.x + a.width && y > a.y && y < a.y + a.height ? "move" : "";
        }
        onPressed: e => {
            if (!root.area) return;
            drag = at(e.x, e.y); from = Qt.point(e.x, e.y);
            if (!drag) { Capture.setArea(e.x, e.y, 40, 40); drag = "se"; }
            start = Capture.area;
        }
        onPositionChanged: e => {
            if (!root.area) { root.hit = Capture.windows.find(w => e.x >= w.x && e.x < w.x + w.width && e.y >= w.y && e.y < w.y + w.height) ?? Qt.rect(0, 0, 0, 0); return; }
            if (!pressed) { grip = at(e.x, e.y); return; }
            const x = Math.max(0, Math.min(width, e.x)), y = Math.max(0, Math.min(height, e.y)), s = start;
            if (drag === "move") return Capture.setArea(s.x + x - from.x, s.y + y - from.y, s.width, s.height);
            // The opposite corner stays where it is.
            const L = drag.includes("w"), T = drag.includes("n"), ax = L ? s.x + s.width : s.x, ay = T ? s.y + s.height : s.y, q = Capture.ratios[Config.o.capRatio], mw = L ? ax : width - ax, mh = T ? ay : height - ay;
            let w = Math.max(40, Math.min(mw, L ? ax - x : x - ax)), h = Math.max(40, Math.min(mh, T ? ay - y : y - ay));
            if (q) { h = w / q; if (h > mh) { h = mh; w = h * q; } }
            Capture.setArea(L ? ax - w : ax, T ? ay - h : ay, w, h);
        }
        onReleased: drag = ""
        onClicked: if (!root.area && root.hit.width) Capture.start(root.hit)
    }
    Repeater {
        model: root.area ? [[0, 0], [1, 0], [0, 1], [1, 1]] : []
        Rectangle { required property var modelData; x: root.r.x + modelData[0] * root.r.width - 8; y: root.r.y + modelData[1] * root.r.height - 8; width: 16; height: 16; radius: 8; color: Theme.a; border { width: 3; color: Theme.p } }
    }
}
