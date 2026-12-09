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
    LazyLoader { active: searchKeep.running || Ui.pop === "search"; Search { screen: root.main } }
    LazyLoader { active: Ui.pop === "wallpaper"; WallpaperPicker { screen: root.main } }
    LazyLoader { active: Ui.island === "capture" && Config.o.capMode !== "Screen"; CaptureOverlay { screen: root.main } }
    LazyLoader { active: Ui.settings; SettingsWindow {} }
    Lock {}
    Idle {}
    Timer { id: searchKeep; interval: 20000 }
    Connections { target: Ui; function onPopChanged() { if (Ui.pop !== "search") searchKeep.restart(); } }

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
        case "dock": Ui.showIsland("dock", 0); break;
        case "dockEnd": if (Ui.island === "dock") Ui.showIsland("", 0); break;
        }
    }

    // From Hyprland keybinds
    Variants {
        model: ["search", "clip", "side", "music", "shot", "power", "lang", "settings", "pick", "lock", "volumeUp", "volumeDown", "mute", "micMute", "brightnessUp", "brightnessDown", "dock", "dockEnd"]
        Scope {
            id: sc
            required property string modelData
            GlobalShortcut { appid: "rice"; name: sc.modelData; onPressed: root.act(sc.modelData) }
        }
    }
    // From a terminal or script:  qs -c rice ipc call ui act side
    IpcHandler {
        target: "ui"
        function act(name: string): void { root.act(name); }
        function page(name: string): void { Ui.openSettings(name); }
        function state(): string { return JSON.stringify({ island: Ui.island, side: Ui.side, pop: Ui.pop, locked: Ui.locked, settings: Ui.settings }); }
        function set(key: string, json: string): string { if (!(key in Config.defaults)) return "unknown setting"; Config.set(key, JSON.parse(json)); return "ok"; }
        function get(key: string): string { return JSON.stringify(Config.o[key]); }
        function importSettings(json: string): bool { return Config.importJson(json); }
    }
}
