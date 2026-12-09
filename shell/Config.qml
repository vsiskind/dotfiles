pragma Singleton
// Every setting, saved to ~/.config/rice/settings.json. The Settings app edits these; nothing else needs a config file.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || home + "/.config") + "/rice"
    readonly property string state: (Quickshell.env("XDG_STATE_HOME") || home + "/.local/state") + "/rice"
    readonly property string repo: Quickshell.shellPath("..")
    readonly property string bin: repo + "/bin"
    property alias o: data

    function set(key, value) { data[key] = value; }
    function flip(key) { data[key] = !data[key]; }
    function reset() { for (const k in defaults) data[k] = JSON.parse(JSON.stringify(defaults[k])); }
    function exportJson(): string {
        const out = {};
        for (const k in defaults) out[k] = data[k];
        return JSON.stringify(out, null, 2);
    }
    // Keeps only known settings of the right type, so a bad file cannot break the desktop.
    function importJson(text): bool {
        let v;
        try { v = JSON.parse(text); } catch (e) { return false; }
        if (!v || typeof v !== "object" || Array.isArray(v)) return false;
        let n = 0;
        for (const k in defaults) {
            if (!(k in v) || typeof v[k] !== typeof defaults[k] || Array.isArray(v[k]) !== Array.isArray(defaults[k])) continue;
            if (Array.isArray(v[k]) && !v[k].every(x => typeof x === "string")) continue;
            data[k] = v[k]; n++;
        }
        return n > 0;
    }

    property var defaults: ({})
    Component.onCompleted: {
        // Remember what the adapter starts with, before the file overrides it.
        const skip = ["objectName"];
        for (const k of Object.keys(blank)) if (!skip.includes(k) && typeof blank[k] !== "function" && !k.endsWith("Changed")) defaults[k] = JSON.parse(JSON.stringify(blank[k]));
    }

    component Settings: JsonAdapter {
        // Wallpaper and color
        property string wallpaper: ""
        property string mode: "Dark"
        property string accentFrom: "Wallpaper"
        property string accent: "#58a6ff"
        property int accentPick: 0      // which of the wallpaper's accents
        property string palette: "Calm"
        property string reveal: "Circle"
        property string icons: "Themed"
        property string font: "Inter"
        // Windows
        property int gap: 8
        property int radius: 14
        property int border: 2
        property bool dim: false
        property int termOpacity: 90
        property string layout: "Split evenly"
        // Motion
        property string motion: "Lively"
        property int speed: 100
        property string wsMotion: "Slide"
        // Top bar
        property string barStyle: "Floating"
        property string logo: "arch"
        property string letter: ""
        property string workspaces: "Layouts"
        property bool showWifi: true
        property bool showVolume: true
        property bool showBattery: true
        property bool showPercent: true
        // Island
        property bool islandDate: true
        property bool islandMusic: true
        property bool islandHover: true
        property string islandClick: "Music"
        property int islandWidth: 204
        property int holdMs: 260
        // Dock
        property var dock: ["helium", "zapfast", "spotifast", "org.gnome.Nautilus", "Alacritty", "code", "rice-settings"]
        property int dockSize: 46
        property bool dockDots: true
        // Panels
        property bool panelsTogether: true
        property int panelWidth: 336
        property var tiles: ["wifi", "bluetooth", "quiet", "saver", "night", "wallpaper", "screenshot", "keyboard"]
        property var left: ["head", "tiles", "sliders", "stats"]
        property var right: ["notes", "timer", "calendar"]
        // Search
        property bool findApps: true
        property bool findFiles: true
        property bool findSettings: true
        property bool findMath: true
        property bool findWeb: true
        property string engine: "DuckDuckGo"
        property int findMax: 6
        // Notifications
        property bool notifyIsland: true
        property int notifySeconds: 5
        property bool quiet: false
        // Lock screen
        property int lockSize: 168
        property int lockWeight: 600
        property bool lockDate: true
        // Screenshots
        property string capType: "Photo"
        property string capMode: "Screen"
        property int capDelay: 0
        property bool capPointer: false
        property bool capAudio: true
        property string capRatio: "Free"
        property string capFolder: "Pictures/Screenshots"
        property string capFormat: "PNG"
        property string capFps: "30"
        property string capAfter: "Show preview"
        // Display
        property string scale: "100%"
        property string nightWhen: "Never"
        property int nightWarmth: 50
        // Keyboard and trackpad
        property var layouts: ["us", "latam"]
        property int keyRepeat: 30
        property bool tapClick: true
        property bool naturalScroll: true
        property int pointerSpeed: 50
        property int scrollSpeed: 100
        property int swipeSpeed: 100
        property var gestures: ["3 left|do|slide", "3 right|do|slide", "3 down|do|side"]    // see settings/blocks/Gestures.qml
        property var binds: []      // your own shortcuts; see settings/blocks/Shortcuts.qml
        property string keySide: "A"
        property string keyClip: "V"
        property string keyMusic: "M"
        property string keyShot: "S"
        property string keyPower: "P"
        property string keyLang: "K"
        property string keySettings: "I"
        property string keyPick: "W"
        property string keyLock: "L"
        // Power
        property int dimMinutes: 3
        property int sleepMinutes: 10
        property string powerKey: "Show menu"
        property int saverAt: 20
        // Quick note card
        property string note: ""
    }

    Settings { id: blank }

    FileView {
        id: file
        path: root.dir + "/settings.json"
        watchChanges: true
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: saver.restart()
        // The terminal used to be foot
        onLoaded: if (data.dock.includes("foot")) data.dock = data.dock.map(id => id === "foot" ? "Alacritty" : id)
        onLoadFailed: error => { if (error === FileViewError.FileNotFound) saver.restart(); }
        adapter: Settings { id: data }
    }
    Timer { id: saver; interval: 250; onTriggered: file.writeAdapter() }
}
