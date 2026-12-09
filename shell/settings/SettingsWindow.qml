// The Settings app: everything you can change, in one window.
import QtQuick
import Quickshell
import qs
import qs.services
import qs.widgets

FloatingWindow {
    id: root
    title: "Settings"
    implicitWidth: 980; implicitHeight: 660
    minimumSize: Qt.size(760, 480)
    color: Theme.p
    visible: true
    onVisibleChanged: if (!visible) Ui.settings = false

    property string query: ""
    property string waiting: ""     // shortcut being changed
    property string note: ""

    // Rows: ["tog", key, label]  ["seg", key, label, options]  ["sl", key, label, from, to, unit]  ["key", key, label]  ["fix", "", label, keys]  ["own", block, arg]
    readonly property var pages: ({
        "Wallpaper and color": ["paintbrush_fill", "Look", [
            ["Wallpaper", [["own", "Walls"], ["seg", "reveal", "Change animation", ["Circle", "Fade"]]]],
            ["Color", [["seg", "mode", "Mode", ["Dark", "Light"]], ["seg", "accentFrom", "Accent color", ["Wallpaper", "My choice"]], ["own", "Accents"], ["seg", "palette", "Color strength", ["Muted", "Calm", "Vivid"]]]]]],
        "Icons and text": ["textformat", "Look", [["App icons", [["seg", "icons", "Style", ["Themed", "Colorful"]]]], ["Text", [["seg", "font", "Font", ["Inter", "Mono"]]]]]],
        "Windows": ["rectangle_split_3x1_fill", "Look", [
            ["Layout", [["seg", "layout", "New windows", ["Split evenly", "Stack on the right"]], ["sl", "gap", "Space between windows", 0, 24, " px"], ["sl", "radius", "Corner radius", 0, 24, " px"]]],
            ["Focus", [["sl", "border", "Active window outline", 0, 4, " px"], ["tog", "dim", "Dim other windows"]]],
            ["Terminal", [["sl", "termOpacity", "Background opacity", 50, 100, "%"]]]]],
        "Animations": ["sparkles", "Look", [["Motion", [["seg", "motion", "Style", ["Off", "Calm", "Lively"]], ["sl", "speed", "Speed", 50, 200, "%"], ["seg", "wsMotion", "Switching workspaces", ["Slide", "Fade"]]]]]],
        "Top bar": ["macwindow", "Desktop", [
            ["Top left icon", [["own", "Logos"]]],
            ["Layout", [["seg", "barStyle", "Style", ["Floating", "Full"]], ["seg", "workspaces", "Workspaces", ["Layouts", "Dots", "Numbers"]]]],
            ["Show on the right", [["tog", "showWifi", "Wi-Fi"], ["tog", "showVolume", "Sound"], ["tog", "showBattery", "Battery"], ["tog", "showPercent", "Battery percentage"]]]]],
        "Island": ["capsule_fill", "Desktop", [
            ["Always show", [["tog", "islandDate", "Date"], ["tog", "islandMusic", "Music"], ["sl", "islandWidth", "Width", 170, 280, " px"]]],
            ["Behavior", [["tog", "islandHover", "Widen on hover"], ["seg", "islandClick", "Click opens", ["Music", "Dock", "Panels"]], ["sl", "holdMs", "Hold Super before the dock opens", 150, 600, " ms"]]]]],
        "Panels": ["sidebar_left", "Desktop", [
            ["Behavior", [["tog", "panelsTogether", "Open both panels together"], ["sl", "panelWidth", "Width", 320, 380, " px"]]],
            ["Left panel", [["own", "ListEdit", "left"]]], ["Right panel", [["own", "ListEdit", "right"]]], ["Quick buttons", [["own", "ListEdit", "tiles"]]]]],
        "Dock": ["rectangle_dock", "Desktop", [["Look", [["sl", "dockSize", "Icon size", 36, 56, " px"], ["tog", "dockDots", "Mark open apps"]]], ["Apps", [["own", "ListEdit", "dock"]]]]],
        "Search": ["search", "Desktop", [
            ["Include", [["tog", "findApps", "Apps"], ["tog", "findFiles", "Files"], ["tog", "findSettings", "Settings and actions"], ["tog", "findMath", "Calculator"], ["tog", "findWeb", "Web search"]]],
            ["Results", [["seg", "engine", "Search engine", ["DuckDuckGo", "Google", "Brave", "Startpage"]], ["sl", "findMax", "Most results to show", 3, 8, ""]]]]],
        "Notifications": ["bell_fill", "Desktop", [["Island", [["tog", "notifyIsland", "Show notifications in the island"], ["sl", "notifySeconds", "Show for", 2, 10, " s"], ["tog", "quiet", "Quiet: only list them in the panel"]]]]],
        "Lock screen": ["lock_fill", "Desktop", [["Clock", [["sl", "lockSize", "Size", 90, 220, " px"], ["sl", "lockWeight", "Thickness", 300, 800, ""], ["tog", "lockDate", "Show the date"]]]]],
        "Screenshots": ["camera_viewfinder", "Desktop", [
            ["Start with", [["seg", "capMode", "Capture", ["Screen", "Window", "Area"]], ["seg", "capType", "Type", ["Photo", "Video"]], ["tog", "capPointer", "Include the pointer"]]],
            ["Save", [["seg", "capFolder", "Folder", ["Pictures/Screenshots", "Pictures", "Desktop"]], ["seg", "capFormat", "Photo format", ["PNG", "JPG"]], ["seg", "capFps", "Video frames per second", ["30", "60"]], ["tog", "capAudio", "Record sound"], ["seg", "capAfter", "Afterward", ["Show preview", "Copy"]]]]]],
        "Wi-Fi": ["wifi", "Device", [["Networks", [["own", "Wifi"]]]]],
        "Bluetooth": ["bluetooth", "Device", [["Devices", [["own", "Bluetooth"]]]]],
        "Display": ["desktopcomputer", "Device", [["Size", [["seg", "scale", "Text size in apps", ["90%", "100%", "110%", "125%"]]]], ["Night light", [["seg", "nightWhen", "Turn on", ["Never", "After sunset", "Always"]], ["sl", "nightWarmth", "Warmth", 10, 100, "%"]]]]],
        "Sound": ["speaker_2_fill", "Device", [["Output", [["own", "Sound"]]]]],
        "Keyboard": ["keyboard", "Device", [
            ["Languages", [["own", "ListEdit", "layouts"]]], ["Typing", [["sl", "keyRepeat", "Repeat speed", 10, 60, " per s"]]],
            ["Your shortcuts", [["own", "Shortcuts"]]],
            ["Shortcuts", [["key", "keySide", "Panels"], ["key", "keyClip", "Clipboard"], ["key", "keyMusic", "Music"], ["key", "keyShot", "Screenshot"], ["key", "keyPower", "Power"], ["key", "keyLang", "Switch language"], ["key", "keySettings", "Settings"], ["key", "keyPick", "Wallpaper"], ["key", "keyLock", "Lock"]]],
            ["Apps", [["fix", "", "Search", "Super + Space"], ["fix", "", "Dock", "Hold Super"], ["fix", "", "Terminal", "Super + Enter"], ["fix", "", "Files", "Super + Shift + F"], ["fix", "", "Browser", "Super + Shift + Enter"]]],
            ["Windows", [["fix", "", "Close", "Super + W"], ["fix", "", "Full screen", "Super + F"], ["fix", "", "Float", "Super + T"], ["fix", "", "Change the split", "Super + J"], ["fix", "", "Move between windows", "Super + Arrows"], ["fix", "", "Swap windows", "Super + Shift + Arrows"], ["fix", "", "Next window", "Alt + Tab"], ["fix", "", "Narrower or wider", "Super + - or ="], ["fix", "", "Drag a window", "Super + Click"], ["fix", "", "Resize a window", "Super + Right click"]]],
            ["Workspaces", [["fix", "", "Go to workspace 1 to 10", "Super + 1 to 0"], ["fix", "", "Send a window there", "Super + Shift + 1 to 0"], ["fix", "", "Next workspace", "Super + Tab"], ["fix", "", "Previous workspace", "Super + Shift + Tab"], ["fix", "", "Emergency exit", "Ctrl + Alt + Backspace"]]]]],
        "Trackpad": ["hand_draw_fill", "Device", [["Speed and feel", [["sl", "pointerSpeed", "Pointer speed", 0, 100, "%"], ["tog", "tapClick", "Tap to click"], ["sl", "scrollSpeed", "Scrolling speed", 20, 300, "%"], ["tog", "naturalScroll", "Natural scrolling"], ["sl", "swipeSpeed", "Workspace swipe speed", 50, 250, "%"]]], ["Three fingers", [["own", "Gestures", "3"]]], ["Four fingers", [["own", "Gestures", "4"]]]]],
        "Power": ["power", "Device", [["When idle", [["sl", "dimMinutes", "Dim the screen after", 1, 15, " min"], ["sl", "sleepMinutes", "Lock and sleep after", 2, 60, " min"]]], ["Power button", [["seg", "powerKey", "Pressing it", ["Show menu", "Sleep", "Nothing"]]]], ["Battery", [["sl", "saverAt", "Turn on battery saver at", 5, 50, "%"]]]]],
        "Software": ["cube_box_fill", "System", [["Updates", [["own", "Updates"]]], ["Get apps", [["own", "Apps", "find"]]], ["Your apps", [["own", "Apps", "installed"]]]]],
        "Default apps": ["square_stack_3d_up_fill", "System", [["Open with", [["own", "DefaultApps"]]]]],
        "Backup": ["arrow_down_circle_fill", "System", [["Your setup", [["own", "Backup"]]]]]
    })
    readonly property var names: Object.keys(pages)
    readonly property string page: pages[Ui.settingsPage] ? Ui.settingsPage : names[0]
    readonly property var shortcuts: pages["Keyboard"][2].find(s => s[0] === "Shortcuts")[1].map(r => r[1])
    // What is on the right: one page, or everything matching the search
    readonly property var sections: {
        const q = query.trim().toLowerCase();
        if (!q) return pages[page][2];
        const out = [];
        for (const p of names) {
            const rows = [];
            for (const [h, rs] of pages[p][2]) for (const r of rs) if ((p + " " + h + " " + (r[0] === "own" ? "" : r[2])).toLowerCase().includes(q)) rows.push(r);
            if (rows.length) out.push([p, rows]);
        }
        return out;
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: e => {
            if (!root.waiting) { if (e.key === Qt.Key_Escape) Ui.settings = false; return; }
            e.accepted = true;
            if (e.key === Qt.Key_Escape) { root.waiting = root.note = ""; return; }
            const k = e.text.toUpperCase();
            if (!/^[A-Z]$/.test(k)) return;
            const used = root.waiting !== "keyPick" && root.shortcuts.find(s => s !== root.waiting && s !== "keyPick" && Config.o[s] === k);
            if (used || ((root.waiting === "keyPick" ? ["B", "F"] : ["W", "T", "F", "J"]).includes(k))) { root.note = (root.waiting === "keyPick" ? "Super + Shift + " : "Super + ") + k + " is already used. Press another letter."; return; }
            Config.set(root.waiting, k);
            root.waiting = root.note = "";
        }
        id: keys

        Rectangle {
            id: nav
            width: 244; height: parent.height
            color: Theme.c
            Field { id: find; x: 14; y: 16; width: 216; height: 38; color: Theme.p; placeholder: "Search settings"; onEdited: { root.query = text; view.contentY = 0; } }
            ListView {
                anchors { fill: parent; topMargin: 62; leftMargin: 12; rightMargin: 12; bottomMargin: 12 }
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.names
                section.property: "group"
                delegate: Column {
                    id: nv
                    required property string modelData
                    required property int index
                    readonly property string group: root.pages[modelData][1]
                    readonly property bool on: !root.query && modelData === root.page
                    width: ListView.view.width
                    Txt { visible: nv.index === 0 || root.pages[root.names[nv.index - 1]][1] !== nv.group; height: 36; leftPadding: 14; bottomPadding: 5; verticalAlignment: Text.AlignBottom; text: nv.group; quiet: true; font { pixelSize: 12; weight: 500 } }
                    Rectangle {
                        width: parent.width; height: 36; radius: 12
                        color: nv.on ? Theme.a : nvArea.containsMouse ? Theme.c2 : "transparent"
                        Accessible.role: Accessible.PageTab
                        Accessible.name: nv.modelData
                        activeFocusOnTab: true
                        border { width: activeFocus ? 2 : 0; color: Theme.t }
                        function go() { find.text = ""; root.query = ""; root.note = root.waiting = ""; Ui.settingsPage = nv.modelData; view.contentY = 0; }
                        Keys.onReturnPressed: go()
                        Keys.onSpacePressed: go()
                        Icon { x: 14; anchors.verticalCenter: parent.verticalCenter; name: root.pages[nv.modelData][0]; size: 18; color: nv.on ? Theme.o : Theme.t }
                        Txt { x: 44; anchors.verticalCenter: parent.verticalCenter; text: nv.modelData; color: nv.on ? Theme.o : Theme.t; font.pixelSize: 14 }
                        MouseArea { id: nvArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.go() }
                    }
                }
            }
        }

        Flickable {
            id: view
            anchors { left: nav.right; right: parent.right; top: parent.top; bottom: parent.bottom }
            contentHeight: body.implicitHeight + 60
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Column {
                id: body
                x: 34; y: 24; width: view.width - 68
                Txt { text: root.query ? (root.sections.length ? "Results" : "Nothing found") : root.page; font { family: "Inter Display"; pixelSize: 28; weight: 600; letterSpacing: -.8 } }
                Repeater {
                    model: root.sections
                    Column {
                        id: sec
                        required property var modelData
                        width: body.width
                        Txt { height: 44; leftPadding: 4; bottomPadding: 8; verticalAlignment: Text.AlignBottom; text: sec.modelData[0]; quiet: true; font { pixelSize: 14; weight: 500 } }
                        Rectangle {
                            width: parent.width; height: rows.implicitHeight + 4; radius: 20; color: Theme.c
                            Column {
                                id: rows
                                x: 18; y: 2; width: parent.width - 36
                                Repeater {
                                    model: sec.modelData[1]
                                    Loader {
                                        id: ld
                                        required property var modelData
                                        required property int index
                                        width: rows.width
                                        sourceComponent: modelData[0] === "own" ? own : line
                                        Component { id: line; SettingRow { row: ld.modelData; first: ld.index === 0; waiting: root.waiting === ld.modelData[1]; onAsk: { root.note = ""; root.waiting = ld.modelData[1]; keys.forceActiveFocus(); } } }
                                        Component { id: own; Loader { width: rows.width; Component.onCompleted: setSource("blocks/" + ld.modelData[1] + ".qml", ld.modelData[2] ? { arg: ld.modelData[2] } : {}) } }
                                    }
                                }
                            }
                        }
                    }
                }
                Txt { topPadding: 12; text: root.note; color: Theme.a; font.pixelSize: 14; visible: !!text }
            }
        }
    }
}
