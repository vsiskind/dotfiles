// Spotlight: an empty box until you type. Also shows clipboard history.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.services
import qs.widgets

PanelWindow {
    id: root
    readonly property bool open: Ui.pop === "search"
    anchors.top: true
    margins.top: 160
    implicitWidth: 640
    implicitHeight: 20 + 66 + 52 * 8
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    property bool shown: open
    visible: shown
    Timer { id: gone; interval: Theme.t2 + 80; onTriggered: root.shown = false }
    WlrLayershell.namespace: "rice-search"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: box; radius: box.radius }

    property var results: []
    property var extra: []          // slower results: math, files
    property int sel: 0
    property var clips: []
    readonly property var engines: ({ DuckDuckGo: "https://duckduckgo.com/?q=", Google: "https://www.google.com/search?q=", Brave: "https://search.brave.com/search?q=", Startpage: "https://www.startpage.com/do/search?q=" })

    onOpenChanged: if (open) { gone.stop(); shown = true; begin(); } else gone.restart()
    Connections { target: Ui; function onClipChanged() { if (root.open) root.begin(); } }
    Component.onCompleted: if (open) begin()
    function begin() {
        field.text = ""; extra = []; clips = []; sel = 0; results = [];
        field.forceActiveFocus();
        if (Ui.clip) clipList.running = true;
    }

    Process {
        id: clipList
        command: ["sh", "-c", "cliphist list | head -60"]
        stdout: StdioCollector { onStreamFinished: { root.clips = text.split("\n").filter(Boolean).map(l => ({ id: l.split("\t")[0], text: l.slice(l.indexOf("\t") + 1) })); root.find(); } }
    }

    // Higher is better; 0 means no match.
    function score(name: string, q: string): int {
        const n = name.toLowerCase();
        if (n === q) return 100;
        if (n.startsWith(q)) return 90;
        if (n.split(/[\s.\-_]+/).some(w => w.startsWith(q))) return 70;
        if (q.length > 1 && n.includes(q)) return 50;
        if (q.length > 2) { let i = 0; for (const ch of n) if (ch === q[i]) i++; if (i === q.length) return 20; }
        return 0;
    }
    function find() {
        const q = field.text.trim(), l = q.toLowerCase(), o = Config.o;
        if (Ui.clip) {
            results = clips.filter(c => c.text.toLowerCase().includes(l)).slice(0, 8).map(c => ({ glyph: c.text.startsWith("[[ binary") ? "photo_fill" : /^https?:/.test(c.text) ? "link" : "doc_on_clipboard_fill", name: c.text.startsWith("[[ binary") ? "Picture" : c.text, note: "Copy", run: () => Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy', "sh", c.id]) }));
            sel = 0; return;
        }
        let r = [];
        if (q) {
            const add = (list, s) => { for (const x of list) { const v = score(x.name, l); if (v) r.push(Object.assign(x, { score: v + s })); } };
            if (o.findApps) {
                add(Desk.apps.map(e => ({ icon: e.icon, name: e.name, note: Desk.windowOf(e) ? "Switch to window" : "Open", run: () => Desk.launch(e) })), 5);
                add([{ icon: "preferences-system", name: "Settings", note: "Open", run: () => Ui.openSettings("") }], 5);
            }
            if (o.findSettings) {
                add(["Wallpaper and color", "Icons and text", "Windows", "Animations", "Top bar", "Island", "Panels", "Dock", "Search", "Notifications", "Lock screen", "Screenshots", "Wi-Fi", "Bluetooth", "Display", "Sound", "Keyboard", "Trackpad", "Power", "Software", "Default apps", "Backup"].map(p => ({ glyph: "gear_alt_fill", name: p, note: "Settings", run: () => Ui.openSettings(p) })), -5);
                add([{ glyph: "photo_fill", name: "Change wallpaper", note: "Action", run: () => { Desk.scanWallpapers(); Ui.togglePop("wallpaper", false); } }, { glyph: "doc_on_clipboard_fill", name: "Clipboard history", note: "Action", keep: true, run: () => Ui.clip = true },
                    { glyph: "camera_viewfinder", name: "Take a screenshot", note: "Action", run: () => Ui.capture() }, { glyph: "lock_fill", name: "Lock", note: "Action", run: () => Ui.lock() }, { glyph: "cube_box_fill", name: "Install or remove apps", note: "Action", run: () => Ui.openSettings("Software") }, { glyph: "arrow_down_circle_fill", name: "Update the system", note: "Action", run: () => Ui.openSettings("Software") }, { glyph: "power", name: "Shut down or restart", note: "Action", run: () => Ui.showIsland("power", 0) }], -4);
            }
            r.sort((x, y) => y.score - x.score || x.name.localeCompare(y.name));
            const math = extra.filter(x => x.math), room = Math.max(1, o.findMax - (o.findWeb ? 1 : 0) - math.length);
            // Files compete by name, but a couple always get a place when there are any
            const files = extra.filter(x => !x.math).map(x => Object.assign(x, { score: score(x.name, l) || 10 })).sort((x, y) => y.score - x.score);
            const keep = Math.min(2, files.length, room), top = [...r, ...files.slice(keep)].sort((x, y) => y.score - x.score).slice(0, room - keep);
            r = [...math, ...top, ...files.slice(0, keep)];
            if (o.findWeb) r.push({ glyph: "search", name: q, note: "Search " + o.engine, run: () => Desk.openUrl(engines[o.engine] + encodeURIComponent(q)) });
        }
        results = r; sel = 0;
    }
    function run(i: int) {
        const r = results[i];
        if (!r) return;
        if (!r.keep) Ui.pop = "";
        r.run();
    }

    Timer {
        id: slow
        interval: 180
        onTriggered: {
            const q = field.text.trim();
            if (Ui.clip || !q) return;
            if (Config.o.findMath && /\d/.test(q) && (/[-+*\/^%()]/.test(q) || /\b(to|in)\b/.test(q)) && q.length < 80) { calc.q = q; calc.exec(["qalc", "-t", "-m", "800", "--", q]); }
            if (Config.o.findFiles && q.length > 1) { files.q = q; files.exec(["fd", "--type", "f", "--type", "d", "--max-depth", "6", "--max-results", "40", "--exclude", "node_modules", "--fixed-strings", "--", q, Config.home]); }
        }
    }
    Process {
        id: calc
        property string q
        stdout: StdioCollector { onStreamFinished: { const v = text.trim(); if (v && v !== calc.q && calc.q === field.text.trim() && !/error|warning/i.test(v)) { root.extra = [{ math: true, glyph: "plus_slash_minus", name: v, note: "Copy", run: () => Quickshell.clipboardText = v }, ...root.extra.filter(x => !x.math)]; root.find(); } } }
    }
    // fd prints folders with a slash at the end
    function file(p: string): var {
        const folder = p.endsWith("/"), path = p.replace(/\/$/, ""), ext = (path.match(/\.(\w+)$/)?.[1] ?? "").toLowerCase();
        const glyph = folder ? "folder_fill" : /^(png|jpe?g|webp|gif|svg|heic)$/.test(ext) ? "photo_fill" : /^(mp4|mkv|webm|mov)$/.test(ext) ? "film_fill" : /^(mp3|flac|ogg|wav|m4a)$/.test(ext) ? "music_note" : "doc_text_fill";
        return { glyph: glyph, name: path.split("/").pop(), note: path.slice(0, path.lastIndexOf("/")).replace(Config.home, "~") || "~", run: () => Quickshell.execDetached(["xdg-open", path]) };
    }
    Process {
        id: files
        property string q
        stdout: StdioCollector { onStreamFinished: { if (files.q !== field.text.trim()) return; root.extra = [...root.extra.filter(x => x.math), ...text.trim().split("\n").filter(Boolean).map(root.file)]; root.find(); } }
    }

    Rectangle {
        id: box
        x: 10; y: root.open ? 10 : 2
        width: 620
        height: 66 + root.results.length * 52
        radius: 28
        color: Theme.p
        border { width: 1; color: Theme.line }
        opacity: root.open ? 1 : 0
        clip: true
        Behavior on height { NumberAnimation { duration: Theme.t2; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease } }
        Behavior on y { NumberAnimation { duration: Theme.t2; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.ease } }
        Behavior on opacity { NumberAnimation { duration: Theme.t1 } }

        Icon { x: 22; y: 21; name: Ui.clip ? "doc_on_clipboard_fill" : "search"; size: 24; color: Theme.m }
        TextInput {
            id: field
            x: 60; y: 6; width: parent.width - 82; height: 54
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            focus: true
            color: Theme.t
            selectionColor: Theme.a; selectedTextColor: Theme.o
            font { family: Theme.font; pixelSize: 22; letterSpacing: -.3 }
            Accessible.name: Ui.clip ? "Search clipboard" : "Search"
            onTextChanged: { root.extra = []; root.find(); slow.restart(); }
            Keys.onEscapePressed: Ui.pop = ""
            Keys.onDownPressed: root.sel = root.results.length ? (root.sel + 1) % root.results.length : 0
            Keys.onUpPressed: root.sel = root.results.length ? (root.sel - 1 + root.results.length) % root.results.length : 0
            Keys.onTabPressed: root.sel = root.results.length ? (root.sel + 1) % root.results.length : 0
            onAccepted: root.run(root.sel)
            Txt { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !field.text; text: Ui.clip ? "Search clipboard" : "Search"; quiet: true; font: field.font }
        }
        Column {
            x: 6; y: 60; width: parent.width - 12
            Repeater {
                model: root.results
                Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    width: parent.width; height: 52; radius: 22
                    color: index === root.sel ? Theme.c2 : "transparent"
                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.name + ", " + modelData.note
                    Loader { x: 14; anchors.verticalCenter: parent.verticalCenter; sourceComponent: row.modelData.glyph ? glyph : pic }
                    Component { id: pic; AppIcon { size: 32; icon: row.modelData.icon } }
                    Component { id: glyph; Rectangle { width: 32; height: 32; radius: 9; color: row.index === root.sel ? Theme.p : Theme.c2; Icon { anchors.centerIn: parent; name: row.modelData.glyph; size: 18 } } }
                    Txt { x: 60; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 60 - end.width - 30; text: row.modelData.name.replace(/\s+/g, " "); font.pixelSize: 15 }
                    Txt { id: end; anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } text: row.modelData.note ?? ""; quiet: true }
                    MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: root.sel = row.index; onClicked: root.run(row.index) }
                }
            }
        }
    }
}
