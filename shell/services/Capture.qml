pragma Singleton
// Screenshots and screen recordings.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs

Singleton {
    id: root
    property rect area: Qt.rect(263, 190, 840, 472)
    property var screen: Quickshell.screens[0] ?? null
    readonly property int sw: screen?.width ?? 1366
    readonly property int sh: screen?.height ?? 768
    readonly property var ratios: ({ Free: 0, "16:9": 16 / 9, "4:3": 4 / 3, Square: 1 })
    property bool recording: false
    property int seconds: 0
    property int countdown: 0
    property string file: ""
    property string label: ""
    property var pending: null

    // Windows on this workspace, for "click a window"
    readonly property var windows: {
        Desk.tilesRev;
        const ws = Hyprland.focusedWorkspace;
        return ws ? ws.toplevels.values.map(t => t.lastIpcObject).filter(o => o && o.at && o.size).map(o => Qt.rect(o.at[0], o.at[1], o.size[0], o.size[1])) : [];
    }

    function setArea(x: real, y: real, w: real, h: real): void {
        const q = ratios[Config.o.capRatio] || 0;
        w = Math.max(40, Math.min(sw, w)); h = Math.max(40, Math.min(sh, h));
        if (q) { h = w / q; if (h > sh) { h = sh; w = h * q; } if (h < 40) { h = 40; w = h * q; } }
        area = Qt.rect(Math.round(Math.max(0, Math.min(sw - w, x))), Math.round(Math.max(0, Math.min(sh - h, y))), Math.round(w), Math.round(h));
    }

    function start(r): void {
        pending = r;
        if (Config.o.capDelay > 0) { countdown = Config.o.capDelay; Ui.showIsland("count", 0); tick.restart(); }
        else { Ui.showIsland("", 0); settle.restart(); }
    }
    function cancel(): void { tick.stop(); settle.stop(); countdown = 0; pending = null; }
    Timer { id: tick; interval: 1000; repeat: true; onTriggered: if (--root.countdown <= 0) { stop(); Ui.showIsland("", 0); settle.restart(); } }
    // Let the island finish closing so it is not in the picture.
    Timer { id: settle; interval: Theme.t3 + 90; onTriggered: root.go() }
    Connections { target: Ui; function onIslandChanged() { if (root.countdown > 0 && Ui.island !== "count") root.cancel(); } }

    function go(): void {
        if (!pending) return;
        const r = pending, video = Config.o.capType === "Video", dir = Config.home + "/" + (video ? "Videos" : Config.o.capFolder);
        const ext = video ? "mp4" : Config.o.capFormat === "JPG" ? "jpg" : "png";
        file = dir + "/" + Qt.formatDateTime(new Date(), "yyyy-MM-dd hh.mm.ss") + "." + ext;
        const ox = screen?.x ?? 0, oy = screen?.y ?? 0;
        const geo = Math.round(r.x + ox) + "," + Math.round(r.y + oy) + " " + Math.round(r.width) + "x" + Math.round(r.height);
        pending = null;
        if (video) { seconds = 0; recording = true; Ui.showIsland("", 0); rec.exec([Config.bin + "/rice-record", file, geo, Config.o.capFps, Config.o.capAudio ? "1" : "0"]); }
        else shot.exec(["sh", "-c", 'mkdir -p "$(dirname "$1")" && grim ${4:+-c} -t "$3" -g "$2" "$1" && wl-copy < "$1"', "sh", file, geo, ext === "jpg" ? "jpeg" : "png", Config.o.capPointer ? "1" : ""]);
    }
    function done(text: string): void { label = text; Ui.showIsland("shot", 6000); }
    Process { id: shot; onExited: code => root.done(code ? "Screenshot failed" : Config.o.capAfter === "Copy" ? "Copied" : "Screenshot saved") }
    Process { id: rec; onExited: code => { const ok = root.seconds > 0 || code === 0; root.recording = false; root.done(ok ? "Recording saved" : "Recording failed"); } }
    Timer { interval: 1000; repeat: true; running: root.recording; onTriggered: root.seconds++ }
    function stop(): void { rec.signal(2); }

    function copy(): void { Quickshell.execDetached(["sh", "-c", 'case "$1" in *.mp4) printf "file://%s\\n" "$1" | wl-copy -t text/uri-list;; *) wl-copy < "$1";; esac', "sh", file]); label = "Copied"; }
    function edit(): void { Quickshell.execDetached(file.endsWith(".mp4") ? ["xdg-open", file] : ["satty", "-f", file, "-o", file]); Ui.showIsland("", 0); }
    function remove(): void { Quickshell.execDetached(["gio", "trash", file]); Ui.showIsland("", 0); }
}
