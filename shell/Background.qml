// The wallpaper. Drawn here so no separate wallpaper program has to run.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.services

PanelWindow {
    id: root
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.p
    WlrLayershell.namespace: "rice-wallpaper"
    WlrLayershell.layer: WlrLayer.Background

    property string shown: ""
    readonly property string wanted: "file://" + Desk.wallpaper
    onWantedChanged: next.source = wanted
    Component.onCompleted: next.source = wanted

    Image { id: base; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(root.width, root.height); asynchronous: true; cache: false }

    // The new picture grows out of the island as a circle, then replaces the old one.
    ClippingRectangle {
        id: hole
        property real d: 0
        x: root.width / 2 - d / 2; y: 24 - d / 2; width: d; height: d
        radius: Config.o.reveal === "Circle" ? d / 2 : 0
        color: "transparent"
        // Stays up until the old picture has been swapped for the new one, so nothing flashes in between
        property bool swapping: false
        visible: anim.running || fade.running || swapping
        Image {
            id: next
            x: -hole.x; y: -hole.y; width: root.width; height: root.height
            fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(root.width, root.height); asynchronous: true; cache: false
            onStatusChanged: {
                if (status === Image.Error && source != "") { if (root.shown === "") base.source = "file://" + Config.repo + "/wallpapers/geometric-circles.jpg"; return; }
                if (status !== Image.Ready) return;
                if (root.shown === "" || Theme.k === 0) root.finish();
                else if (Config.o.reveal === "Circle") { hole.opacity = 1; anim.restart(); }
                else { hole.d = 2 * Math.hypot(root.width, root.height); fade.restart(); }
            }
        }
        NumberAnimation { id: anim; target: hole; property: "d"; from: 0; to: 2 * Math.hypot(root.width / 2, root.height); duration: Theme.t3 * 2; easing.type: Easing.InOutCubic; onFinished: root.finish() }
        NumberAnimation { id: fade; target: hole; property: "opacity"; from: 0; to: 1; duration: Theme.t3; onFinished: root.finish() }
    }
    function finish() {
        if (hole.d === 0) { hole.d = 2 * Math.hypot(root.width, root.height); hole.opacity = 1; }
        hole.swapping = true;
        shown = next.source; base.source = shown;
    }
    Connections { target: base; function onStatusChanged() { if (base.status === Image.Ready) { hole.swapping = false; hole.d = 0; next.source = ""; } } }
}
