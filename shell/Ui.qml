pragma Singleton
// What is open right now. Widgets only read this and call these functions.
import QtQuick
import Quickshell
import qs.services

Singleton {
    id: root
    property string island: ""      // "" dock music level toast shot lang power wifi bluetooth sound capture count record
    property string side: ""        // "" left right both
    property string pop: ""         // "" search wallpaper
    property bool clip: false       // search is showing clipboard history
    property bool locked: false
    property bool settings: false
    property string settingsPage: "Wallpaper and color"
    property bool islandHovered: false
    property int islandMs: 0
    property bool dockHeld: false   // the dock is open because Super is held, not because it was clicked
    // Views that stay until you are done with them
    readonly property bool menuOpen: ["music", "power", "wifi", "bluetooth", "sound"].includes(island) || (island === "dock" && !dockHeld)
    onIslandChanged: if (island !== "dock") dockHeld = false
    onSideChanged: if (side === "" && menuOpen) showIsland("", 0)

    readonly property bool leftOpen: side === "left" || side === "both"
    readonly property bool rightOpen: side === "right" || side === "both"

    Timer { id: hide; onTriggered: root.showIsland("") }
    onIslandHoveredChanged: {
        if (island === "dock" && !dockHeld) islandMs = 800;
        if (!islandMs) return;
        if (islandHovered) hide.stop(); else { hide.interval = Math.min(islandMs, 1200); hide.restart(); }
    }

    function showIsland(view: string, ms: int): void {
        hide.stop();
        if (!view && Capture.recording) view = "record";
        islandMs = ms || 0;
        island = view;
        if (islandMs) { hide.interval = islandMs; if (!islandHovered) hide.start(); }
    }
    function toggleIsland(view: string): void { showIsland(island === view ? "" : view, 0); }

    function togglePop(view: string, clipboard: bool): void {
        const same = pop === view && clip === !!clipboard;
        clip = !!clipboard;
        pop = same ? "" : view;
        if (pop === "wallpaper") side = "";
        showIsland("", 0);
    }
    function toggleSide(which: string): void {
        if (Config.o.panelsTogether || !which) which = "both";
        const other = which === "left" ? "right" : which === "right" ? "left" : "";
        side = side === which ? "" : side === other && other ? "both" : side === "both" ? other : which;
        if (pop !== "search") pop = "";
    }
    function closeAll(): void { pop = ""; side = ""; showIsland("", 0); }
    function openSettings(page: string): void {
        if (page) settingsPage = page;
        closeAll();
        settings = true;
    }
    function capture(): void { pop = ""; side = ""; showIsland("capture", 0); }
    function lock(): void { closeAll(); locked = true; }
}
