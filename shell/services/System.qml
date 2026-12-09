pragma Singleton
// Battery, sound, brightness, music and usage numbers.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs

Singleton {
    id: root

    // ---- Battery
    // The laptop's own battery: the combined "display device" reports the charger on some laptops (Chromebooks), so it jumps to 100%
    readonly property var bat: UPower.devices.values.find(d => d.isLaptopBattery) ?? UPower.displayDevice
    readonly property bool hasBattery: bat?.isLaptopBattery ?? false
    readonly property real reported: (bat?.percentage ?? 1) * 100
    readonly property int charge: Math.round(guessing ? guess : reported)
    // Some batteries (Chromebooks) claim 100% the moment the charger goes in. Then count up from the last real
    // level by how fast it's actually charging, and only show 100 once it stops charging.
    property real guess: -1
    // A sudden jump up is the firmware, not the battery; it's real only once charging is done
    readonly property bool guessing: guess >= 0 && reported > guess + 2 && bat.state !== UPowerDeviceState.FullyCharged
    onReportedChanged: if (bat?.state !== UPowerDeviceState.Charging && (guess < 0 || reported <= guess + 2)) guess = reported
    Connections {
        target: root.bat
        function onStateChanged() {
            const s = root.bat.state;
            if (s === UPowerDeviceState.FullyCharged || s === UPowerDeviceState.PendingCharge) root.guess = root.reported;
            else if (s !== UPowerDeviceState.Charging && root.reported <= root.guess + 2) root.guess = root.reported;
        }
    }
    Timer {
        interval: 20000; repeat: true; running: root.guessing && root.bat.state === UPowerDeviceState.Charging
        onTriggered: if (root.bat.energyCapacity > 0) root.guess = Math.min(99, root.guess + Math.abs(root.bat.changeRate) * interval / 3600000 / root.bat.energyCapacity * 100)
    }
    Component.onCompleted: if (hasBattery && bat.state !== UPowerDeviceState.Charging) guess = reported
    // The battery's own state: UPower's plugged-in flag is wrong on some laptops (Chromebooks). Full on the charger counts too.
    readonly property bool charging: hasBattery && (bat.state === UPowerDeviceState.Charging || (bat.state === UPowerDeviceState.FullyCharged && !UPower.onBattery))
    readonly property string batteryNote: {
        if (!hasBattery) return "Plugged in";
        const s = charging ? bat.timeToFull : bat.timeToEmpty;
        if (charging && charge >= 99) return "Fully charged";
        if (!s) return charging ? "Charging" : "On battery";
        const h = Math.floor(s / 3600), m = Math.round(s % 3600 / 60), t = h >= 1 ? (m >= 30 ? h + 1 : h) + (h === 1 && m < 30 ? " hour" : " hours") : m + " minutes";
        return charging ? "Full in about " + t : "About " + t + " left";
    }
    property bool saver: PowerProfiles.profile === PowerProfile.PowerSaver
    function setSaver(on: bool): void { PowerProfiles.profile = on ? PowerProfile.PowerSaver : PowerProfile.Balanced; }
    property bool warned: false
    onChargeChanged: {
        if (!hasBattery || charging) { warned = false; return; }
        if (charge <= Config.o.saverAt && !warned) {
            warned = true;
            setSaver(true);
            Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "Battery", "Battery at " + charge + "%", "Battery saver is on."]);
        }
    }

    // ---- Sound
    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property int volume: Math.round((sink?.audio?.volume ?? 0) * 100)
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool micOn: !(source?.audio?.muted ?? true)
    readonly property var outputs: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    function nodeName(n): string { return n?.nickname || n?.description || n?.name || ""; }
    function setVolume(v: int): void { if (sink?.audio) { sink.audio.muted = false; sink.audio.volume = Math.max(0, Math.min(100, v)) / 100; } }
    function toggleMute(): void { if (sink?.audio) sink.audio.muted = !sink.audio.muted; }
    function toggleMic(): void { if (source?.audio) source.audio.muted = !source.audio.muted; }
    function setOutput(n): void { Pipewire.preferredDefaultAudioSink = n; }

    // ---- Brightness
    property int brightness: 70
    property bool hasBacklight: false
    Process {
        running: true
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector { onStreamFinished: { const p = parseInt(text.split(",")[3]); if (!isNaN(p)) { root.brightness = p; root.hasBacklight = true; } } }
    }
    Process { id: bright; onExited: if (root.wanted !== root.sent) root.sendBrightness() }
    property int wanted: -1
    property int sent: -1
    function sendBrightness(): void { sent = wanted; bright.exec(["brightnessctl", "-q", "-c", "backlight", "set", sent + "%"]); }
    function setBrightness(v: int): void {
        brightness = wanted = Math.max(2, Math.min(100, v));
        if (!bright.running) sendBrightness();
    }
    // Keys: change the level, and show it in the island.
    property string levelOf: "volume"
    function nudgeVolume(d: int): void { setVolume(volume + d); levelOf = "volume"; Ui.showIsland("level", 1500); }
    function nudgeMute(): void { toggleMute(); levelOf = "volume"; Ui.showIsland("level", 1500); }
    function nudgeBrightness(d: int): void { setBrightness(brightness + d); levelOf = "brightness"; Ui.showIsland("level", 1500); }

    // ---- Music: whatever is playing, else whatever was last
    readonly property var players: Mpris.players.values
    readonly property var player: players.find(p => p.isPlaying) ?? players.find(p => p.trackTitle) ?? null
    readonly property bool hasMusic: !!player && !!player.trackTitle
    readonly property bool playing: player?.isPlaying ?? false
    property real position: 0
    Timer { interval: 1000; repeat: true; running: root.playing && Ui.island === "music"; triggeredOnStart: true; onTriggered: root.position = root.player?.position ?? 0 }
    function clock(s: real): string { s = Math.max(0, Math.floor(s)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0"); }

    // ---- Processor, memory and storage: only measured while the left panel is open
    property real cpu: 0
    property real memUsed: 0
    property real memTotal: 1
    property real diskUsed: 0
    property real diskTotal: 1
    property var lastCpu: null
    FileView { id: stat; path: "/proc/stat"; blockLoading: true }
    FileView { id: mem; path: "/proc/meminfo"; blockLoading: true }
    Process {
        id: df
        command: ["df", "-B1", "--output=used,size", Config.home]
        stdout: StdioCollector { onStreamFinished: { const v = text.trim().split("\n").pop().trim().split(/\s+/).map(Number); if (v[1]) { root.diskUsed = v[0]; root.diskTotal = v[0] + (v[1] - v[0]); } } }
    }
    Timer {
        interval: 2500; repeat: true; triggeredOnStart: true
        running: Ui.leftOpen || Ui.rightOpen
        onTriggered: {
            stat.reload(); mem.reload();
            const n = stat.text().split("\n")[0].trim().split(/\s+/).slice(1).map(Number), idle = n[3] + (n[4] || 0), all = n.slice(0, 8).reduce((x, y) => x + y, 0);
            if (root.lastCpu && all > root.lastCpu[1]) root.cpu = 1 - (idle - root.lastCpu[0]) / (all - root.lastCpu[1]);
            root.lastCpu = [idle, all];
            const kb = key => Number((mem.text().match(new RegExp("^" + key + ":\\s+(\\d+)", "m")) || [0, 0])[1]);
            root.memTotal = kb("MemTotal") * 1024; root.memUsed = root.memTotal - kb("MemAvailable") * 1024;
            if (!df.running) df.running = true;
        }
    }
    function gb(b: real): string { return (b / 1073741824).toFixed(b < 10737418240 ? 1 : 0); }

    // ---- Stay awake, night light
    property bool awake: false
    property bool night: false
    onNightChanged: Quickshell.execDetached(night ? ["sh", "-c", "pkill hyprsunset; exec hyprsunset -t " + (6000 - Config.o.nightWarmth * 30)] : ["pkill", "hyprsunset"])
    function applyNight(): void {
        const h = new Date().getHours();
        night = Config.o.nightWhen === "Always" || (Config.o.nightWhen === "After sunset" && (h >= 19 || h < 7));
    }
    Connections { target: Config.o; function onNightWhenChanged() { root.applyNight(); } }
    Timer { interval: 900000; repeat: true; running: Config.o.nightWhen === "After sunset"; triggeredOnStart: true; onTriggered: root.applyNight() }
}
