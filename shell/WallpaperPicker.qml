// Slanted wallpaper cards. Click one, or use the arrow keys.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.widgets

PanelWindow {
    id: root
    anchors { left: true; right: true }
    implicitHeight: 300
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "rice-picker"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    Component.onCompleted: Desk.scanWallpapers()

    Flickable {
        id: flick
        anchors { fill: parent; leftMargin: 70; rightMargin: 70 }
        contentWidth: Math.max(width, row.x + Math.max(0, Desk.wallpapers.length - 1) * 162 + 440 + 40)
        flickableDirection: Flickable.HorizontalFlick
        boundsBehavior: Flickable.StopAtBounds
        Behavior on contentX { enabled: !flick.moving; NumberAnimation { duration: Theme.t3; easing.type: Easing.OutCubic } }
        function clampX(x) { return Math.max(0, Math.min(contentWidth - width, x)); }
        // Keep the chosen one in the middle; cards are 150 wide, the chosen one 440, with 12 between.
        function center() { const i = Desk.wallpapers.indexOf(Desk.wallpaper); if (i >= 0) contentX = clampX(row.x + i * 162 + 220 - width / 2); }
        Connections { target: Desk; function onWallpaperChanged() { flick.center(); } function onWallpapersChanged() { Qt.callLater(flick.center); } }
        // A trackpad or wheel scrolls up and down; here that moves sideways.
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: e => {
                const px = e.pixelDelta.x || e.pixelDelta.y, ad = e.angleDelta.x || e.angleDelta.y;
                flick.contentX = flick.clampX(flick.contentX - (px ? px * 1.5 : ad));
            }
        }
        focus: true
        Keys.onEscapePressed: Ui.pop = ""
        Keys.onReturnPressed: Ui.pop = ""
        Keys.onLeftPressed: move(-1)
        Keys.onRightPressed: move(1)
        function move(d) { const l = Desk.wallpapers, i = Math.max(0, l.indexOf(Desk.wallpaper)); if (l.length) Desk.setWallpaper(l[Math.max(0, Math.min(l.length - 1, i + d))]); }
        MouseArea { width: Math.max(flick.width, flick.contentWidth); height: flick.height; onClicked: Ui.pop = "" }
        Row {
            id: row
            x: Math.max(40, (flick.width - (Math.max(0, Desk.wallpapers.length - 1) * 162 + 440)) / 2); y: 25
            spacing: 12
            Repeater {
                model: Desk.wallpapers
                RoundImage {
                    id: card
                    required property string modelData
                    readonly property bool on: modelData === Desk.wallpaper
                    width: on ? 440 : 150; height: 250; radius: 18
                    color: Theme.p
                    transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -.158, 0, 20, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                    Behavior on width { NumberAnimation { duration: Theme.t3; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease } }
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.split("/").pop().replace(/\.\w+$/, "").replace(/-/g, " ")
                    // The picture keeps one size and is slanted back upright, so it never stretches.
                    Image {
                        anchors.centerIn: parent
                        width: 520; height: 293
                        source: "file://" + card.modelData
                        sourceSize: Qt.size(520, 293)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        transform: Matrix4x4 { matrix: Qt.matrix4x4(1, .158, 0, -23, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                    }
                    Rectangle { anchors.fill: parent; radius: 18; color: "transparent"; border { width: card.on ? 3 : 0; color: Theme.a } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Desk.setWallpaper(card.modelData); Ui.pop = ""; } }
                }
            }
        }
    }
}
