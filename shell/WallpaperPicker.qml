// Slanted wallpaper cards. Arrow keys move, Enter or a click sets it.
// Stays loaded after closing, so opening it again is instant.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.widgets

PanelWindow {
    id: root
    readonly property bool open: Ui.pop === "wallpaper"
    anchors { left: true; right: true }
    implicitHeight: 300
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: open
    WlrLayershell.namespace: "rice-picker"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property int cur: 0
    onOpenChanged: if (open) begin()
    Component.onCompleted: begin()
    function begin() {
        Desk.scanWallpapers();
        cur = Math.max(0, Desk.wallpapers.indexOf(Desk.wallpaper));
        Qt.callLater(flick.center, false);
        flick.forceActiveFocus();
    }
    function pick(i: int) {
        const w = Desk.wallpapers[i];
        Ui.pop = "";
        if (w && w !== Desk.wallpaper) Desk.setWallpaper(w);
    }
    Connections { target: Desk; function onWallpapersChanged() { root.cur = Math.max(0, Desk.wallpapers.indexOf(Desk.wallpaper)); Qt.callLater(flick.center, false); } }

    Flickable {
        id: flick
        anchors { fill: parent; leftMargin: 70; rightMargin: 70 }
        readonly property int count: Desk.wallpapers.length
        readonly property real start: Math.max(40, (width - (Math.max(0, count - 1) * 162 + 440)) / 2)
        contentWidth: Math.max(width, start + Math.max(0, count - 1) * 162 + 440 + 40)
        flickableDirection: Flickable.HorizontalFlick
        boundsBehavior: Flickable.StopAtBounds
        focus: true
        Keys.onEscapePressed: Ui.pop = ""
        Keys.onReturnPressed: root.pick(root.cur)
        Keys.onEnterPressed: root.pick(root.cur)
        Keys.onLeftPressed: move(-1)
        Keys.onRightPressed: move(1)
        function move(d) { if (count) { root.cur = Math.max(0, Math.min(count - 1, root.cur + d)); center(true); } }
        onWidthChanged: center(false)
        function clampX(x) { return Math.max(0, Math.min(contentWidth - width, x)); }
        // Keep the highlighted one in the middle; cards are 150 wide, the highlighted one 440, with 12 between.
        function center(animate) { slide.enabled = animate; contentX = clampX(start + root.cur * 162 + 220 - width / 2); slide.enabled = true; }
        Behavior on contentX { id: slide; enabled: !flick.moving; NumberAnimation { duration: Theme.t3; easing.type: Easing.OutCubic } }
        // A trackpad or wheel scrolls up and down; here that moves sideways.
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: e => {
                const px = e.pixelDelta.x || e.pixelDelta.y, ad = e.angleDelta.x || e.angleDelta.y;
                slide.enabled = false; flick.contentX = flick.clampX(flick.contentX - (px ? px * 1.5 : ad)); slide.enabled = true;
            }
        }
        MouseArea { width: Math.max(flick.width, flick.contentWidth); height: flick.height; onClicked: Ui.pop = "" }
        // Drawn with 4x samples, so the slanted edges come out smooth instead of stair-stepped.
        // The frame is wider than the cards because the slant leans them out on both sides.
        Item {
            x: flick.start - 40; width: row.width + 80; height: flick.height
            layer.enabled: true
            layer.samples: 4
            layer.smooth: true
        Row {
            id: row
            x: 40; y: 25
            spacing: 12
            Repeater {
                model: Desk.wallpapers
                Item {
                    id: card
                    required property string modelData
                    required property int index
                    readonly property bool on: index === root.cur
                    width: on ? 440 : 150; height: 250
                    transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -.158, 0, 20, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                    Behavior on width { NumberAnimation { duration: Theme.t3; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease } }
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.split("/").pop().replace(/\.\w+$/, "").replace(/-/g, " ")
                    Accessible.checked: on
                    RoundImage {
                        anchors.fill: parent; radius: 18; color: Theme.p; antialiasing: true
                        // The picture keeps one size and is slanted back upright, so it never stretches.
                        Image {
                            anchors.centerIn: parent
                            width: 520; height: 293
                            source: "file://" + (Desk.thumbs[card.modelData] ?? card.modelData)
                            sourceSize: Qt.size(880, 496)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: !Desk.thumbs[card.modelData]
                            smooth: true; mipmap: true
                            transform: Matrix4x4 { matrix: Qt.matrix4x4(1, .158, 0, -23, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                        }
                    }
                    Rectangle { anchors.fill: parent; radius: 18; color: "transparent"; antialiasing: true; border { width: card.on ? 3 : 0; color: Theme.a } }
                    // The one in use now
                    Rectangle { visible: card.modelData === Desk.wallpaper; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 12 } width: 8; height: 8; radius: 4; color: Theme.a; border { width: 2; color: Theme.p } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.pick(card.index) }
                }
            }
        }
        }
    }
}
