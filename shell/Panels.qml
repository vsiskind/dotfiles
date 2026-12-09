// The left and right panels. Built when first opened, hidden when closed.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.panels

Scope {
    id: root
    required property var screen
    property var others: []

    component Side: PanelWindow {
        id: win
        property bool onLeft: true
        property bool open: false
        property var cards: []
        screen: root.screen
        anchors { top: true; bottom: true; left: win.onLeft; right: !win.onLeft }
        implicitWidth: Config.o.panelWidth + 16
        exclusionMode: ExclusionMode.Normal
        color: "transparent"
        // Shown from the moment it opens until the slide out has finished
        property bool shown: false
        visible: shown
        onOpenChanged: if (open) { gone.stop(); shown = true; } else gone.restart()
        Component.onCompleted: if (open) shown = true
        Timer { id: gone; interval: Theme.t3 + 80; onTriggered: win.shown = false }
        WlrLayershell.namespace: "rice-panel"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        mask: Region { x: 0; y: 0; width: win.open ? win.width : 0; height: win.open ? win.height : 0 }

        Rectangle {
            id: box
            y: 8
            width: Config.o.panelWidth; height: parent.height - 16
            x: win.open && win.backingWindowVisible ? 8 : win.onLeft ? -Config.o.panelWidth - 24 : Config.o.panelWidth + 40
            radius: Theme.panelRadius
            color: Theme.p
            border { width: 1; color: Theme.line }
            Behavior on x { NumberAnimation { duration: Theme.t3; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease } }
            focus: true
            Keys.onEscapePressed: Ui.closeAll()
            Cards { anchors { fill: parent; margins: 10 } names: win.cards }
        }
    }

    LazyLoader { id: l; loading: true; Side { id: leftWin; onLeft: true; open: Ui.leftOpen; cards: Config.o.left } }
    LazyLoader { id: r; loading: true; Side { id: rightWin; onLeft: false; open: Ui.rightOpen; cards: Config.o.right } }

    // A click anywhere else closes the panels.
    HyprlandFocusGrab {
        id: grab
        onCleared: if (Ui.pop !== "search") { Ui.side = ""; if (Ui.menuOpen) Ui.showIsland("", 0); }
    }
    readonly property bool wanted: Ui.side !== "" || Ui.menuOpen
    onWantedChanged: {
        if (wanted) grab.windows = [l.item, r.item, ...root.others].filter(Boolean);
        grab.active = wanted;
    }
    // Search takes over for a moment; afterwards, watch for outside clicks again
    Connections { target: Ui; function onPopChanged() { if (!Ui.pop && root.wanted) grab.active = true; } }
}
