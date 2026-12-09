pragma Singleton
// Wi-Fi (through NetworkManager) and Bluetooth.
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Networking
import qs

Singleton {
    id: root

    // ---- Wi-Fi
    readonly property bool managed: Networking.backend !== NetworkBackendType.None
    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wired: Networking.devices.values.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property bool wifi: managed && Networking.wifiEnabled
    readonly property var networks: {
        if (!device) return [];
        const seen = {};
        return device.networks.values.filter(n => n.name && !seen[n.name] && (seen[n.name] = true))
            .sort((x, y) => y.connected - x.connected || y.known - x.known || y.signalStrength - x.signalStrength).slice(0, 6);
    }
    readonly property var current: networks.find(n => n.connected) ?? null
    readonly property string wifiNote: !managed ? (iwdUp ? "Connected" : "Open") : !wifi ? "Off" : current ? current.name : wired ? "Wired" : "Not connected"
    readonly property bool online: managed ? !!current || wired : iwdUp
    property string asking: ""      // network waiting for a password
    property string failed: ""

    // Scanning costs battery, so only while a Wi-Fi list is on screen.
    readonly property bool scanning: Ui.island === "wifi" || (Ui.settings && Ui.settingsPage === "Wi-Fi")
    onScanningChanged: { if (device) device.scannerEnabled = scanning; if (!scanning) asking = failed = ""; }

    function isOpen(n): bool { return n.security === WifiSecurityType.Open || n.security === WifiSecurityType.Owe; }
    function setWifi(on: bool): void { if (managed) Networking.wifiEnabled = on; }
    function pick(n): void {
        failed = "";
        if (n.connected) n.disconnect();
        else if (n.known || isOpen(n)) n.connect();
        else asking = asking === n.name ? "" : n.name;
    }
    function join(n, password: string): void { asking = ""; n.connectWithPsk(password); }
    Instantiator {
        model: root.networks
        Connections {
            required property var modelData
            target: modelData
            function onConnectionFailed(reason) { root.failed = modelData.name; if (!root.isOpen(modelData)) root.asking = modelData.name; }
        }
    }

    // Omarchy uses iwd instead of NetworkManager. There we only report the connection and open its own tool.
    property bool iwdUp: false
    Process {
        id: iwd
        command: ["sh", "-c", "cat /sys/class/net/wl*/operstate 2>/dev/null | head -1"]
        stdout: StdioCollector { onStreamFinished: root.iwdUp = text.trim() === "up" }
    }
    Timer { interval: 20000; repeat: true; triggeredOnStart: true; running: !root.managed; onTriggered: iwd.running = true }
    function openTool(): void { Quickshell.execDetached(["sh", "-c", "command -v impala >/dev/null && exec alacritty -e impala || exec alacritty -e iwctl"]); Ui.closeAll(); }

    // ---- Bluetooth
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool bt: adapter?.enabled ?? false
    readonly property var devices: {
        const all = adapter ? adapter.devices.values.filter(d => d.name && (d.paired || scanningBt)) : [];
        return all.sort((x, y) => y.connected - x.connected || y.paired - x.paired).slice(0, 6);
    }
    readonly property string btNote: turningOn.running ? "Turning on" : btError ? "Can't turn on" : !adapter ? "None" : !bt ? "Off" : devices.find(d => d.connected)?.name ?? "On"
    readonly property bool scanningBt: Ui.island === "bluetooth" || (Ui.settings && Ui.settingsPage === "Bluetooth")
    onScanningBtChanged: scanBt()
    onBtChanged: { if (bt) btError = ""; scanBt(); }
    function scanBt(): void { if (adapter && bt && adapter.discovering !== scanningBt) adapter.discovering = scanningBt; }
    property string btError: ""
    function setBt(on: bool): void {
        btError = "";
        if (on) turningOn.running = true;
        else { turningOn.running = false; if (adapter) adapter.enabled = false; }
    }
    // Turning it on can fail because it's blocked (as after airplane mode) or its service isn't running, so fix both first.
    Process {
        id: turningOn
        command: ["sh", "-c", `
            rfkill unblock bluetooth
            systemctl is-active -q bluetooth || systemctl enable --now bluetooth
            for i in 1 2 3 4 5; do timeout 3 bluetoothctl power on 2>&1 | grep -q succeeded && exit 0; sleep 0.5; done
            if ! command -v bluetoothctl > /dev/null; then echo "Install bluez-utils to use Bluetooth"
            elif ! systemctl is-active -q bluetooth; then echo "The Bluetooth service couldn't start"
            elif [ -z "$(ls /sys/class/bluetooth 2> /dev/null)" ]; then echo "No Bluetooth adapter found"
            elif rfkill list bluetooth | grep -q "blocked: yes"; then echo "This laptop is blocking Bluetooth"
            else echo "Bluetooth couldn't turn on"; fi`]
        stdout: StdioCollector { onStreamFinished: if (!root.bt) root.btError = text.trim() }
    }
    function pickDevice(d): void {
        if (d.connected) d.disconnect();
        else if (d.paired) d.connect();
        else { d.trusted = true; d.pair(); }
    }
    function deviceIcon(d): string {
        const i = d.icon || "";
        return i.includes("head") ? "headphones" : i.includes("audio") ? "hifispeaker_fill" : i.includes("phone") ? "device_phone_portrait" : i.includes("keyboard") ? "keyboard" : i.includes("mouse") ? "cursor_rays" : "bluetooth";
    }
    function deviceNote(d): string { return d.pairing ? "Pairing" : d.connected ? "Connected" + (d.batteryAvailable ? ", " + Math.round(d.battery * 100) + "%" : "") : d.paired ? "Not connected" : "Pair"; }

    // ---- Airplane mode
    property bool airplane: false
    function setAirplane(on: bool): void { airplane = on; setWifi(!on); setBt(!on); }
}
