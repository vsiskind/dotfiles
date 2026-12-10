pragma Singleton
// Hyprland, apps, icons, notifications, the timer and the wallpaper.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Notifications
import qs

Singleton {
    id: root

    // ---- Hyprland
    function dispatch(lua: string): void { Hyprland.dispatch(lua); }
    function workspace(id: int): void { dispatch("hl.dsp.focus({ workspace = " + id + " })"); Ui.pop = ""; }
    readonly property int current: Hyprland.focusedWorkspace?.id ?? 1
    // Always at least four, so the row does not jump when you visit an empty one
    readonly property int workspaceCount: Math.max(4, Math.min(10, current), ...Hyprland.workspaces.values.filter(w => w.id > 0 && w.id <= 10).map(w => w.id))
    // Windows of a workspace as rectangles from 0 to 1, for the little layout maps
    function tiles(id: int): var {
        const ws = Hyprland.workspaces.values.find(w => w.id === id), mon = ws?.monitor;
        if (!ws || !mon) return [];
        const W = mon.width / (mon.scale || 1), H = mon.height / (mon.scale || 1);
        return ws.toplevels.values.map(t => t.lastIpcObject).filter(o => o && o.at && o.size && !o.floating)
            .map(o => ({ x: (o.at[0] - mon.x) / W, y: (o.at[1] - mon.y) / H, w: o.size[0] / W, h: o.size[1] / H, address: o.address }));
    }
    property int tilesRev: 0
    Timer { id: refresh; interval: 120; onTriggered: { Hyprland.refreshToplevels(); Hyprland.refreshWorkspaces(); settle.restart(); } }
    Timer { id: settle; interval: 80; onTriggered: root.tilesRev++ }
    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (/^(openwindow|closewindow|movewindow|changefloatingmode|fullscreen|workspace|createworkspace|destroyworkspace|configreloaded)/.test(e.name)) refresh.restart();
            if (e.name === "activelayout") {
                const name = e.data.split(",").pop();
                if (root.layoutName && root.layoutName !== name) Ui.showIsland("lang", 1500);
                root.layoutName = name;
            }
        }
    }
    Component.onCompleted: refresh.restart()

    // ---- Keyboard language
    property string layoutName: ""
    readonly property var layoutNames: ({ us: "English (US)", latam: "Spanish (Latin America)", es: "Spanish (Spain)", fr: "French", de: "German", it: "Italian", pt: "Portuguese", br: "Portuguese (Brazil)", ru: "Russian", tr: "Turkish", il: "Hebrew", ara: "Arabic", gb: "English (UK)" })
    readonly property string layoutShort: (layoutName || layoutNames[Config.o.layouts[0]] || "English").replace(/ \(.*/, "")
    function nextLayout(): void { Quickshell.execDetached(["hyprctl", "switchxkblayout", "current", "next"]); }

    // ---- Apps
    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay && !a.runInTerminal).sort((x, y) => x.name.localeCompare(y.name))
    function app(id: string): var { DesktopEntries.applications.values.length; return id === "rice-settings" ? ({ id: id, name: "Settings", icon: "preferences-system" }) : DesktopEntries.byId(id) ?? DesktopEntries.heuristicLookup(id); }
    function windowOf(entry): var {
        if (!entry) return null;
        const names = [entry.id, entry.startupClass, entry.name].filter(Boolean).map(s => s.toLowerCase().replace(/\.desktop$/, ""));
        return Hyprland.toplevels.values.find(t => { const c = (t.lastIpcObject?.class || t.wayland?.appId || "").toLowerCase(); return c && names.includes(c); }) ?? null;
    }
    function launch(entry): void {
        Ui.pop = "";
        if (!entry) return;
        if (entry.id === "rice-settings") return Ui.openSettings("");
        const w = windowOf(entry);
        if (w) dispatch('hl.dsp.focus({ window = "address:0x' + w.address.replace(/^0x/, "") + '" })');
        else entry.execute();
    }

    // ---- The browser. Links go through the same command as the dock, so they land in the browser that's already open
    // instead of starting a second copy that can't open your profile.
    property string browserId: ""
    Process {
        running: true
        command: ["sh", "-c", "xdg-settings get default-web-browser 2>/dev/null || xdg-mime query default x-scheme-handler/https"]
        stdout: StdioCollector { onStreamFinished: root.browserId = text.trim().replace(/\.desktop$/, "") }
    }
    function browser(): var {
        DesktopEntries.applications.values.length;
        return (browserId && app(browserId)) || DesktopEntries.applications.values.find(e => e.categories.includes("WebBrowser")) || null;
    }
    function openBrowser(): void { launch(browser()); }
    function openUrl(url: string): void {
        Ui.pop = "";
        const e = browser();
        if (!e) return Quickshell.execDetached(["xdg-open", url]);
        // %u and %U take the link; other field codes are dropped
        const cmd = e.command.flatMap(a => /^%[uU]$/.test(a) ? [url] : /^%[a-zA-Z]$/.test(a) ? [] : [a]);
        if (!e.command.some(a => /^%[uU]$/.test(a))) cmd.push(url);
        Quickshell.execDetached(cmd);
        const w = windowOf(e);
        if (w) dispatch('hl.dsp.focus({ window = "address:0x' + w.address.replace(/^0x/, "") + '" })');
    }

    // ---- App icons, drawn by bin/rice-icons
    property var iconMap: ({})
    FileView {
        path: Config.state + "/icons/index.json"
        watchChanges: true; printErrors: false; blockLoading: true
        onFileChanged: reload()
        onLoaded: { try { root.iconMap = JSON.parse(text()); } catch (e) { root.iconMap = {}; } }
    }
    function icon(name: string): string {
        const f = iconMap[name];
        return f ? "file://" + Config.state + "/icons/" + f : name.startsWith("/") ? "file://" + name : name && Quickshell.hasThemeIcon(name) ? Quickshell.iconPath(name) : "";
    }

    // ---- Notifications
    property alias notes: server.trackedNotifications
    property var latest: null
    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        imageSupported: true
        bodySupported: true
        onNotification: n => {
            n.tracked = true;
            root.latest = n;
            const urgent = n.urgency === NotificationUrgency.Critical;
            if ((!Config.o.quiet || urgent) && Config.o.notifyIsland && Ui.island !== "capture" && !Ui.locked) Ui.showIsland("toast", Config.o.notifySeconds * 1000);
        }
    }
    function clearNotes(): void { for (const n of [...server.trackedNotifications.values]) n.dismiss(); }
    function noteIcon(n): string {
        if (!n) return icon("");
        // Pictures come as they are; icon names go through our own themed icons
        const named = /^image:\/\/icon\/([^?]+)/.exec(n.image || "");
        if (n.image && !named) return n.image;
        const e = n.desktopEntry ? app(n.desktopEntry) : DesktopEntries.heuristicLookup(n.appName);
        return icon(e?.icon || (named && named[1]) || n.appIcon) || icon("preferences-system-notifications");
    }
    // Go to the app's window wherever it is before the app hears the click, so it shows that one instead of
    // opening another next to you. With no window yet, it opens on an empty workspace of its own.
    function openNote(n): void {
        Ui.showIsland("", 0);
        if (!n) return;
        const a = n.actions.find(x => x.identifier === "default");
        const e = n.desktopEntry ? app(n.desktopEntry) : DesktopEntries.heuristicLookup(n.appName);
        const w = windowOf(e);
        if (w) dispatch('hl.dsp.focus({ window = "address:0x' + w.address.replace(/^0x/, "") + '" })');
        else if (a || e) dispatch('hl.dsp.focus({ workspace = "empty" })');
        if (a) a.invoke();
        else if (e && !w) launch(e);
        else if (!e) Ui.toggleSide("right");
    }

    // ---- Timer
    property int total: 1500
    property int remaining: 1500
    property real endAt: 0
    property bool timing: false
    Timer {
        interval: 250; repeat: true; running: root.timing
        onTriggered: {
            root.remaining = Math.max(0, Math.round((root.endAt - Date.now()) / 1000));
            if (!root.remaining) { root.timing = false; Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "Timer", "Time is up", Math.round(root.total / 60) + " minutes"]); }
        }
    }
    function setTimer(min: int): void { timing = false; total = remaining = min * 60; }
    function toggleTimer(): void {
        if (timing) timing = false;
        else if (!remaining) remaining = total;
        else { endAt = Date.now() + remaining * 1000; timing = true; }
    }

    // ---- Wallpaper and colors
    // shortcut: the four first wallpapers were replaced; drop this once nobody has them saved
    readonly property string wallpaper: Config.o.wallpaper && !/\/wallpapers\/(twilight-lake|alpine-sunset|rose-dunes|foggy-forest|geometric-circles|geometric-pastel|geometric-ribbon|ghibli-farmhouse)\.jpg$/.test(Config.o.wallpaper) ? Config.o.wallpaper : Config.repo + "/wallpapers/nature-misty-lake.jpg"
    property var wallpapers: []
    property var thumbs: ({})       // picture -> small copy
    Process {
        id: scan
        command: ["python3", Config.repo + "/bin/rice-thumbs", Config.repo + "/wallpapers", Config.home + "/Pictures/Wallpapers"]
        stdout: StdioCollector {
            onStreamFinished: {
                const pics = [], small = {};
                for (const l of text.trim().split("
")) { const [p, t] = l.split("	"); if (p && t) { pics.push(p); small[p] = t; } }
                root.thumbs = small;
                if (JSON.stringify(pics) !== JSON.stringify(root.wallpapers)) root.wallpapers = pics;
            }
        }
    }
    // Thumbnails are made in the background at start, so the first open is instant too.
    Timer { interval: 4000; running: true; onTriggered: scan.running = true }
    function scanWallpapers(): void { scan.running = true; }
    function setWallpaper(path: string): void { Config.o.accentPick = 0; Config.o.wallpaper = path; }

    // One recolor at a time; if something changes meanwhile, run once more at the end.
    property bool themeAgain: false
    Process {
        id: theme
        command: [Config.bin + "/rice-theme"]
        onExited: if (root.themeAgain) { root.themeAgain = false; themeSoon.restart(); }
        stderr: SplitParser { onRead: line => console.warn("rice-theme:", line) }
    }
    Timer { id: themeSoon; interval: 400; onTriggered: if (theme.running) root.themeAgain = true; else theme.running = true }
    Connections {
        target: Config.o
        function onWallpaperChanged() { themeSoon.restart(); }
        function onModeChanged() { themeSoon.restart(); }
        function onAccentFromChanged() { themeSoon.restart(); }
        function onAccentChanged() { themeSoon.restart(); }
        function onAccentPickChanged() { themeSoon.restart(); }
        function onPaletteChanged() { themeSoon.restart(); }
        function onIconsChanged() { themeSoon.restart(); }
        function onTermOpacityChanged() { themeSoon.restart(); }
        function onFontChanged() { themeSoon.restart(); }
        function onScaleChanged() { themeSoon.restart(); }
        function onLayoutsChanged() { themeSoon.restart(); }  // the login screen gets them too
    }

    // ---- Settings that Hyprland itself needs: written as a Lua table, then reloaded
    readonly property string hyprLua: {
        const o = Config.o, n = v => Math.round(Number(v) || 0), b = v => v ? "true" : "false", q = s => '"' + String(s).replace(/[^\w %.,-]/g, "") + '"';
        const hex = c => { const s = String(c); return '"rgba(' + (s.length === 9 ? s.slice(3) : s.slice(1)) + 'ff)"'; };
        // Text is quoted so nothing in a command can break out of it.
        const lua = v => '"' + String(v ?? "").replace(/[\x00-\x1f\x7f]/g, " ").replace(/[\\"]/g, "\\$&") + '"';
        const table = l => "{" + l.map(([on, kind, value]) => "{ keys = " + lua(on) + ", kind = " + lua(kind) + ", value = " + lua(value) + " }").join(", ") + "}";
        return "return {\n  " + [
            "gap = " + n(o.gap), "radius = " + n(o.radius), "border = " + n(o.border), "dim = " + b(o.dim), "layout = " + q(o.layout),
            "motion = " + q(o.motion), "speed = " + n(o.speed), "ws_motion = " + q(o.wsMotion), "hold = " + n(o.holdMs),
            "layouts = " + q(o.layouts.join(",")), "repeat_rate = " + n(o.keyRepeat), "tap = " + b(o.tapClick), "natural = " + b(o.naturalScroll), "pointer = " + n(o.pointerSpeed),
            "scroll = " + n(o.scrollSpeed), "swipe = " + n(o.swipeSpeed), "power_key = " + q(o.powerKey),
            "binds = " + table(o.binds.map(v => { const p = v.split("|"); return [p[0], p[2], p.slice(3).join("|")]; })),
            "gestures = " + table(o.gestures.map(v => { const p = v.split("|"); return [p[0], p[1], p.slice(2).join("|")]; })),
            "accent = " + hex(Theme.a), "outline = " + hex(Theme.c2),
            "keys = { side = " + q(o.keySide) + ", clip = " + q(o.keyClip) + ", music = " + q(o.keyMusic) + ", shot = " + q(o.keyShot) + ", power = " + q(o.keyPower) + ", lang = " + q(o.keyLang) + ", settings = " + q(o.keySettings) + ", pick = " + q(o.keyPick) + ", lock = " + q(o.keyLock) + " }"
        ].join(",\n  ") + "\n}\n";
    }
    onHyprLuaChanged: hyprSoon.restart()
    Timer { id: hyprSoon; interval: 350; running: true; onTriggered: if (hyprFile.text() !== root.hyprLua) hyprFile.setText(root.hyprLua) }
    FileView {
        id: hyprFile
        path: Config.state + "/hypr.lua"
        blockLoading: true; printErrors: false; atomicWrites: true
        onSaved: Quickshell.execDetached(["hyprctl", "reload"])
    }
}
