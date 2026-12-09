// The whole desktop. Start it with:  qs -c rice
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.services
import qs.settings

ShellRoot {
    id: root
    settings.watchFiles: false

    Variants {
        model: Quickshell.screens
        Scope {
            required property var modelData
            Background { screen: modelData }
            Bar { id: bar; screen: modelData }
        }
    }

    readonly property var main: Quickshell.screens[0] ?? null
    Island { id: island; screen: root.main }
    Panels { screen: root.main; others: [island] }
    LazyLoader { active: root.keepSearch; Search { screen: root.main } }
    LazyLoader { active: Ui.pop === "wallpaper" || root.keepPicker; WallpaperPicker { screen: root.main } }
    LazyLoader { active: Ui.island === "capture" && Config.o.capMode !== "Screen"; CaptureOverlay { screen: root.main } }
    LazyLoader { active: Ui.settings; SettingsWindow {} }
    Lock {}
    Idle {}
    // Search stays loaded for a little while, so opening it again is instant
    property bool keepSearch: false
    // The picker too, for a minute
    property bool keepPicker: false
    Timer { id: pickerKeep; interval: 60000; onTriggered: root.keepPicker = false }
    Connections { target: Ui; function onPopChanged() { if (Ui.pop === "wallpaper") { pickerKeep.stop(); root.keepPicker = true; } else if (root.keepPicker) pickerKeep.restart(); } }
    Timer { id: searchKeep; interval: 20000; onTriggered: root.keepSearch = false }
    Connections { target: Ui; function onPopChanged() { if (Ui.pop === "search") { searchKeep.stop(); root.keepSearch = true; } else searchKeep.restart(); } }

    function act(name: string): void {
        switch (name) {
        case "search": Ui.togglePop("search", false); break;
        case "clip": Ui.togglePop("search", true); break;
        case "side": Ui.toggleSide(""); break;
        case "music": Ui.toggleIsland("music"); break;
        case "shot": if (Ui.island === "capture") Ui.showIsland("", 0); else Ui.capture(); break;
        case "power": Ui.toggleIsland("power"); break;
        case "wifi": Ui.toggleIsland("wifi"); break;
        case "bluetooth": Ui.toggleIsland("bluetooth"); break;
        case "sound": Ui.toggleIsland("sound"); break;
        case "lang": Desk.nextLayout(); break;
        case "settings": Ui.openSettings(""); break;
        case "pick": Desk.scanWallpapers(); Ui.togglePop("wallpaper", false); break;
        case "lock": Ui.lock(); break;
        case "close": Ui.closeAll(); break;
        case "volumeUp": System.nudgeVolume(5); break;
        case "volumeDown": System.nudgeVolume(-5); break;
        case "mute": System.nudgeMute(); break;
        case "micMute": System.toggleMic(); break;
        case "brightnessUp": System.nudgeBrightness(5); break;
        case "brightnessDown": System.nudgeBrightness(-5); break;
        case "dock": Ui.dockHeld = true; Ui.showIsland("dock", 0); break;
        case "dockOpen": Ui.toggleIsland("dock"); break;
        case "playPause": System.player?.togglePlaying(); break;
        case "nextSong": System.player?.next(); break;
        case "previousSong": System.player?.previous(); break;
        case "dockEnd": if (Ui.island === "dock") Ui.showIsland("", 0); break;
        }
    }

    // From Hyprland keybinds
    Variants {
        model: ["search", "clip", "side", "music", "shot", "power", "lang", "settings", "pick", "lock", "volumeUp", "volumeDown", "mute", "micMute", "brightnessUp", "brightnessDown", "wifi", "bluetooth", "sound", "playPause", "nextSong", "previousSong", "dockOpen", "dock"]
        Scope {
            id: sc
            required property string modelData
            GlobalShortcut { appid: "rice"; name: sc.modelData; onPressed: root.act(sc.modelData) }
        }
    }
    // These two come from letting go of Super, where Hyprland sends "released" instead of "pressed".
    property real lastRelease: 0
    function released(name: string): void {
        if (Date.now() - lastRelease < 150) return;
        lastRelease = Date.now();
        act(name);
    }
    GlobalShortcut { appid: "rice"; name: "dockEnd"; onPressed: root.released("dockEnd"); onReleased: root.released("dockEnd") }
    // From a terminal or script:  qs -c rice ipc call ui act side
    IpcHandler {
        target: "ui"
        function act(name: string): void { root.act(name); }
        function launch(id: string): void { Desk.launch(Desk.app(id)); }
        function browser(): void { Desk.openBrowser(); }
        function page(name: string): void { Ui.openSettings(name); }
        function state(): string { return JSON.stringify({ island: Ui.island, side: Ui.side, pop: Ui.pop, locked: Ui.locked, settings: Ui.settings }); }
        function set(key: string, json: string): string { if (!(key in Config.defaults)) return "unknown setting"; Config.set(key, JSON.parse(json)); return "ok"; }
        function get(key: string): string { return JSON.stringify(Config.o[key]); }
        function importSettings(json: string): bool { return Config.importJson(json); }
    }
}
