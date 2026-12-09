// The island. Its contents sit still on a fixed layer; only the black shape around them changes size.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.widgets

PanelWindow {
    id: root
    anchors.top: true
    margins.top: 8
    implicitWidth: 600
    implicitHeight: 460
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "rice-island"
    WlrLayershell.layer: WlrLayer.Top   // under fullscreen windows, like the bar
    WlrLayershell.keyboardFocus: view === "capture" ? WlrKeyboardFocus.Exclusive : Ui.menuOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region { item: shape; radius: shape.radius }

    readonly property string view: Ui.island
    readonly property bool busy: view !== ""
    readonly property bool hovering: hover.hovered && !busy && Config.o.islandHover && System.hasMusic && Config.o.islandMusic
    readonly property bool music: Config.o.islandMusic && System.hasMusic
    // View: width, height, corner
    readonly property var sizes: ({
        // As wide as its apps (missing ones don't count), but never narrower than the row above them
        dock: [Math.max(music ? Config.o.islandWidth + 176 : Config.o.islandWidth + 20, Math.min(1100, (Desk.apps, Config.o.dock.filter(id => Desk.app(id)).length) * (Config.o.dockSize + 20) + 24)), Config.o.dockSize + 66, 28],
        music: [392, 134, 28], level: [300, 48, 24], toast: [360, 76, 26], shot: [314, 104, 26], lang: [280, 44, 22], power: [452, 116, 28],
        wifi: [380, wifi.implicitHeight + 28, 28], bluetooth: [380, bt.implicitHeight + 28, 28], sound: [380, sound.implicitHeight + 28, 28],
        capture: [540, cap.implicitHeight + 28, 28], count: [100, 60, 28], record: [210, 40, 20]
    })
    readonly property var size: sizes[view] ?? [hovering ? Config.o.islandWidth + 176 : Config.o.islandWidth, 32, 16]

    component View: Item {
        property string name
        readonly property bool on: root.view === name
        width: root.sizes[name][0]; height: root.sizes[name][1]
        x: Math.round((600 - width) / 2) - shape.x
        opacity: on ? 1 : 0
        visible: opacity > 0
        enabled: on
        Behavior on opacity { NumberAnimation { duration: Theme.t1 } }
    }

    Rectangle {
        id: shape
        width: root.size[0]; height: root.size[1]; radius: root.size[2]
        x: (600 - width) / 2
        color: Theme.p
        clip: true
        border { width: root.busy ? 1 : 0; color: Theme.line }
        Behavior on width { NumberAnimation { duration: Theme.t3; easing.type: Easing.BezierSpline; easing.bezierCurve: root.busy ? Theme.spring : Theme.ease } }
        Behavior on height { NumberAnimation { duration: Theme.t3; easing.type: Easing.BezierSpline; easing.bezierCurve: root.busy ? Theme.spring : Theme.ease } }
        Behavior on radius { NumberAnimation { duration: Theme.t3; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease } }
        HoverHandler { id: hover; onHoveredChanged: Ui.islandHovered = hovered }
        focus: true
        Keys.onEscapePressed: Ui.closeAll()

        MouseArea {
            width: parent.width; height: 32
            enabled: !root.busy || root.view === "dock"
            cursorShape: Qt.PointingHandCursor
            Accessible.role: Accessible.Button
            Accessible.name: "Open island"
            onClicked: root.view === "dock" ? Ui.showIsland("", 0) : Config.o.islandClick === "Panels" ? Ui.toggleSide("") : Ui.toggleIsland(Config.o.islandClick === "Dock" || !System.hasMusic ? "dock" : "music")
        }

        // ---- The small pill, and the top row of the dock
        Item {
            id: mini
            x: -shape.x; width: 600; height: 32
            readonly property bool rowOpen: root.hovering || root.view === "dock"
            readonly property int inset: root.view === "dock" ? 18 : 5
            opacity: !root.busy || root.view === "dock" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.t1 } }

            Row {
                anchors.centerIn: parent
                Txt { text: Qt.formatDateTime(clock.date, "h:mm"); font { pixelSize: 13; weight: 600; features: ({ tnum: 1 }) } }
                Txt { visible: Config.o.islandDate; text: "  " + Qt.formatDateTime(clock.date, "ddd d"); quiet: true; font { pixelSize: 13; weight: 500 } }
            }
            Rectangle {
                id: art
                visible: root.music
                x: shape.x + mini.inset; y: 5; width: 22; height: 22; radius: 11; color: Theme.c2; clip: true
                RoundImage { anchors.fill: parent; radius: 11; source: System.player?.trackArtUrl ?? "" }
            }
            Txt { x: art.x + 31; width: 100; height: 32; verticalAlignment: Text.AlignVCenter; text: System.player?.trackTitle ?? ""; opacity: mini.rowOpen && root.music ? 1 : 0; Behavior on opacity { NumberAnimation { duration: Theme.t2 } } }
            // Right end: bars, or the timer, or music buttons while open
            Txt { visible: Desk.timing; x: shape.x + shape.width - width - mini.inset - 8; height: 32; verticalAlignment: Text.AlignVCenter; text: System.clock(Desk.remaining); color: Theme.a; font { weight: 600; features: ({ tnum: 1 }) } }
            Row {
                visible: root.music && !Desk.timing
                opacity: mini.rowOpen ? 0 : 1
                x: shape.x + shape.width - width - mini.inset - 4; height: 32; spacing: 2
                Behavior on opacity { NumberAnimation { duration: Theme.t1 } }
                Repeater { model: [7, 13, 9, 5]; Rectangle { required property int modelData; anchors.verticalCenter: parent.verticalCenter; width: 3; height: System.playing ? modelData : 3; radius: 2; color: Theme.a } }
            }
            Row {
                visible: root.music && !Desk.timing && opacity > 0
                opacity: mini.rowOpen ? 1 : 0
                x: shape.x + shape.width - width - mini.inset; height: 32
                Behavior on opacity { NumberAnimation { duration: Theme.t2 } }
                IconButton { width: 30; height: 28; y: 2; base: "transparent"; icon: "backward_fill"; iconSize: 16; label: "Previous song"; onClicked: System.player?.previous() }
                IconButton { width: 30; height: 28; y: 2; base: "transparent"; icon: System.playing ? "pause_fill" : "play_fill"; iconSize: 16; label: "Play or pause"; onClicked: System.player?.togglePlaying() }
                IconButton { width: 30; height: 28; y: 2; base: "transparent"; icon: "forward_fill"; iconSize: 16; label: "Next song"; onClicked: System.player?.next() }
            }
        }

        // ---- Dock
        View {
            name: "dock"
            Row {
                y: 38
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 20
                Repeater {
                    model: Config.o.dock
                    Item {
                        id: slot
                        required property string modelData
                        readonly property var entry: Desk.app(modelData)
                        visible: !!entry
                        width: Config.o.dockSize; height: Config.o.dockSize + 18
                        Accessible.role: Accessible.Button
                        Accessible.name: entry?.name ?? ""
                        AppIcon { y: slotArea.containsMouse ? 0 : 3; size: Config.o.dockSize; icon: slot.entry?.icon ?? ""; Behavior on y { NumberAnimation { duration: Theme.t2; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spring } } }
                        Rectangle { visible: Config.o.dockDots && (Desk.tilesRev, !!Desk.windowOf(slot.entry)); anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 2 } width: 6; height: 4; radius: 2; color: Theme.a }
                        MouseArea { id: slotArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { Ui.showIsland("", 0); Desk.launch(slot.entry); } }
                    }
                }
            }
        }

        // ---- Music
        View {
            name: "music"
            RoundImage { id: cover; x: 18; y: 16; width: 72; height: 72; radius: 12; source: System.player?.trackArtUrl ?? ""; Rectangle { anchors.fill: parent; z: -1; radius: 12; color: Theme.c2 } }
            Column {
                anchors { left: cover.right; leftMargin: 14; right: ctl.left; rightMargin: 8; verticalCenter: cover.verticalCenter }
                spacing: 2
                Txt { width: parent.width; text: System.player?.trackTitle ?? "Nothing playing"; font { pixelSize: 16; weight: 600 } }
                Txt { width: parent.width; text: System.player?.trackArtist ?? ""; quiet: true; font.pixelSize: 14 }
            }
            Row {
                id: ctl
                anchors { right: parent.right; rightMargin: 18; verticalCenter: cover.verticalCenter }
                spacing: 4
                IconButton { base: "transparent"; over: Theme.c; icon: "backward_fill"; label: "Previous"; anchors.verticalCenter: parent.verticalCenter; onClicked: System.player?.previous() }
                IconButton { width: 44; height: 44; base: Theme.a; over: Theme.a; tint: Theme.o; icon: System.playing ? "pause_fill" : "play_fill"; label: "Play or pause"; onClicked: System.player?.togglePlaying() }
                IconButton { base: "transparent"; over: Theme.c; icon: "forward_fill"; label: "Next"; anchors.verticalCenter: parent.verticalCenter; onClicked: System.player?.next() }
            }
            Txt { id: t0; x: 18; width: 34; anchors.verticalCenter: prog.verticalCenter; text: System.clock(System.position); quiet: true; font { pixelSize: 12; features: ({ tnum: 1 }) } }
            Slide { id: prog; x: 56; y: 98; width: parent.width - 112; to: Math.max(1, System.player?.length ?? 1); value: System.position; label: "Song position"; onMoved: v => { if (System.player?.canSeek) { System.player.position = v; System.position = v; } } }
            Txt { anchors { right: parent.right; rightMargin: 18; verticalCenter: prog.verticalCenter } text: System.clock(System.player?.length ?? 0); quiet: true; font { pixelSize: 12; features: ({ tnum: 1 }) } }
        }

        // ---- Volume or brightness
        View {
            name: "level"
            readonly property bool vol: System.levelOf === "volume"
            readonly property int n: vol ? (System.muted ? 0 : System.volume) : System.brightness
            Icon { x: 18; anchors.verticalCenter: parent.verticalCenter; name: parent.vol ? (parent.n ? "speaker_2_fill" : "speaker_slash_fill") : "sun_max_fill"; size: 20 }
            Meter { x: 52; width: 190; height: 8; anchors.verticalCenter: parent.verticalCenter; value: parent.n / 100 }
            Txt { anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter } text: parent.n; font { weight: 600; features: ({ tnum: 1 }) } }
        }

        // ---- Notification
        View {
            name: "toast"
            AppIcon { x: 18; anchors.verticalCenter: parent.verticalCenter; size: 42; source: Desk.noteIcon(Desk.latest) }
            Column {
                anchors { left: parent.left; leftMargin: 74; right: parent.right; rightMargin: 52; verticalCenter: parent.verticalCenter }
                Txt { width: parent.width; text: Desk.latest?.summary ?? ""; font { pixelSize: 14; weight: 600 } }
                Txt { width: parent.width; visible: !!text; text: (Desk.latest?.body ?? "").replace(/<[^>]*>/g, "").replace(/\s+/g, " "); quiet: true; font.pixelSize: 14 }
            }
            Txt { anchors { right: parent.right; rightMargin: 18; top: parent.top; topMargin: 18 } text: "now"; quiet: true; font.pixelSize: 12 }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Desk.openNote(Desk.latest) }
        }

        // ---- After a screenshot
        View {
            name: "shot"
            RoundImage { x: 12; y: 12; width: 142; height: 80; radius: 14; source: Capture.file && !Capture.file.endsWith(".mp4") && Ui.island === "shot" ? "file://" + Capture.file : ""; Rectangle { anchors.fill: parent; z: -1; radius: 14; color: Theme.c; Icon { anchors.centerIn: parent; name: "videocam_fill"; size: 28; color: Theme.m } } }
            Column {
                x: 170; anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Txt { text: Capture.label; font { pixelSize: 14; weight: 600 } }
                Row {
                    spacing: 8
                    IconButton { icon: "square_on_square"; label: "Copy"; onClicked: Capture.copy() }
                    IconButton { icon: Capture.file.endsWith(".mp4") ? "play_fill" : "pencil"; label: "Open"; onClicked: Capture.edit() }
                    IconButton { icon: "trash_fill"; label: "Delete"; onClicked: Capture.remove() }
                }
            }
        }

        // ---- Keyboard language
        View {
            name: "lang"
            Row { anchors.centerIn: parent; spacing: 10; Icon { name: "globe"; size: 20 } Txt { anchors.verticalCenter: parent.verticalCenter; text: Desk.layoutName; font.weight: 600 } }
        }

        // ---- Power
        View {
            name: "power"
            Row {
                anchors.centerIn: parent
                spacing: 4
                Repeater {
                    model: [["Lock", "lock_fill", null], ["Sleep", "moon_zzz_fill", ["systemctl", "suspend"]], ["Log out", "square_arrow_right", "exit"], ["Restart", "arrow_2_circlepath", ["systemctl", "reboot"]], ["Shut down", "power", ["systemctl", "poweroff"]]]
                    Rectangle {
                        id: pw
                        required property var modelData
                        width: 82; height: 92; radius: 18
                        color: pwArea.containsMouse ? Theme.c : "transparent"
                        Accessible.role: Accessible.Button
                        Accessible.name: modelData[0]
                        activeFocusOnTab: true
                        border { width: activeFocus ? 2 : 0; color: Theme.a }
                        function run() {
                            Ui.closeAll();
                            if (!modelData[2]) Ui.lock();
                            else if (modelData[2] === "exit") Desk.dispatch("hl.dsp.exit()");
                            else { if (modelData[0] === "Sleep") Ui.lock(); Quickshell.execDetached(modelData[2]); }
                        }
                        Keys.onReturnPressed: run()
                        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 10; width: 46; height: 46; radius: 23; color: Theme.c2; Icon { anchors.centerIn: parent; name: pw.modelData[1]; size: 21 } }
                        Txt { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 10 } text: pw.modelData[0] }
                        MouseArea { id: pwArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: pw.run() }
                    }
                }
            }
        }

        // ---- Wi-Fi, Bluetooth, sound
        View { name: "wifi"; WifiList { id: wifi; x: 14; y: 14; width: 352; header: true } }
        View { name: "bluetooth"; BluetoothList { id: bt; x: 14; y: 14; width: 352; header: true } }
        View { name: "sound"; SoundList { id: sound; x: 14; y: 14; width: 352; header: true } }

        // ---- Screenshot choices
        View { name: "capture"; CaptureMenu { id: cap; x: 16; y: 14; width: 508 } }
        View { name: "count"; Txt { anchors.centerIn: parent; text: Capture.countdown; font { pixelSize: 28; weight: 600 } } }
        View {
            name: "record"
            Rectangle { x: 16; anchors.verticalCenter: parent.verticalCenter; width: 10; height: 10; radius: 5; color: "#ff5d52" }
            Txt { x: 36; anchors.verticalCenter: parent.verticalCenter; text: System.clock(Capture.seconds); font { weight: 600; features: ({ tnum: 1 }) } }
            IconButton { anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter } width: 30; height: 30; base: Theme.c2; icon: "stop_fill"; iconSize: 14; label: "Stop recording"; onClicked: Capture.stop() }
        }
    }
    SystemClock { id: clock; precision: SystemClock.Minutes }
}
