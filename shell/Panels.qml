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
        visible: open || slide.running
        WlrLayershell.namespace: "rice-panel"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        mask: Region { item: box; radius: box.radius }

        Rectangle {
            id: box
            y: 8
            width: Config.o.panelWidth; height: parent.height - 16
            x: win.open ? 8 : win.onLeft ? -Config.o.panelWidth - 24 : Config.o.panelWidth + 40
            radius: Theme.panelRadius
            color: Theme.p
            border { width: 1; color: Theme.line }
            Behavior on x { NumberAnimation { id: slide; duration: Theme.t3; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease } }
            focus: true
            Keys.onEscapePressed: Ui.closeAll()
            Cards { anchors { fill: parent; margins: 10 } names: win.cards; live: win.visible }
        }
    }

    LazyLoader { id: l; loading: true; Side { id: leftWin; onLeft: true; open: Ui.leftOpen; cards: Config.o.left } }
    LazyLoader { id: r; loading: true; Side { id: rightWin; onLeft: false; open: Ui.rightOpen; cards: Config.o.right } }

    // A click anywhere else closes the panels.
    HyprlandFocusGrab {
        id: grab
        onCleared: if (Ui.pop !== "search") Ui.side = ""
    }
    Connections {
        target: Ui
        function onSideChanged() {
            if (Ui.side) grab.windows = [l.item, r.item, ...root.others].filter(Boolean);
            grab.active = Ui.side !== "";
        }
    }
}
