pragma Singleton
// Updates, and installing or removing apps. Checking needs no password; changing anything opens a terminal,
// so you see what pacman asks and type your password there, never into the shell.
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Singleton {
    id: root

    // yay or paru, if you have one: they also cover the AUR
    property string helper: ""
    Process {
        running: true
        command: ["sh", "-c", "command -v yay || command -v paru"]
        stdout: StdioCollector { onStreamFinished: root.helper = text.trim().split("/").pop() }
    }
    // What this desktop is built from: removing these would break it
    readonly property var needed: ["quickshell", "hyprland", "matugen", "foot", "grim", "wf-recorder", "wl-clipboard", "cliphist", "python-pillow", "fd", "libqalculate", "brightnessctl", "playerctl", "upower", "hyprsunset", "hyprpolkitagent", "bluez", "bluez-utils", "pacman-contrib", "xdg-desktop-portal-hyprland", "nautilus", "satty", "pacman", "sudo", "linux", "systemd", "mesa"]
    readonly property bool busy: term.running

    // ---- Updates
    property var updates: []        // [{ name, from, to }]
    property bool checking: false
    property date checked
    property int told: 0            // how many we last sent a notice about
    function check(): void { if (!checkRun.running && !term.running) { checking = true; checkRun.running = true; } }
    Process {
        id: checkRun
        command: ["sh", "-c", 'checkupdates 2>/dev/null; [ -n "$1" ] && "$1" -Qua 2>/dev/null; true', "sh", root.helper]
        stdout: StdioCollector {
            onStreamFinished: {
                const seen = {};
                root.updates = text.split("\n").map(l => l.trim().match(/^(\S+) (\S+) -> (\S+)$/)).filter(m => m && !seen[m[1]] && (seen[m[1]] = true)).map(m => ({ name: m[1], from: m[2], to: m[3] }));
                root.checking = false; root.checked = new Date();
                if (root.updates.length > root.told) Quickshell.execDetached(["notify-send", "-a", "Updates", "-i", "system-software-update", root.updates.length + (root.updates.length === 1 ? " update is ready" : " updates are ready"), "Install them in Settings, under Software."]);
                root.told = root.updates.length;
            }
        }
    }
    // A first look shortly after login, then every three hours
    Timer { interval: 90000; running: true; onTriggered: { root.check(); every.running = true; } }
    Timer { id: every; interval: 3 * 3600 * 1000; repeat: true; onTriggered: root.check() }
    function updateAll(): void { run((helper ? helper + " -Syu" : "sudo pacman -Syu"), "Updating"); }

    // ---- Find apps to install
    property var found: []          // [{ name, repo, version, about, installed }]
    property bool searching: false
    property string query: ""
    function search(q: string): void {
        q = q.trim(); query = q;
        if (q.length < 2) { found = []; return; }
        searching = true; finder.exec(["sh", "-c", 'pacman -Ss -- "$1"; [ -n "$2" ] && "$2" -Ssa -- "$1"; true', "sh", q, helper]);
    }
    Process {
        id: finder
        stdout: StdioCollector {
            onStreamFinished: {
                const out = [], l = text.split("\n"), q = root.query.toLowerCase();
                for (let i = 0; i < l.length; i++) {
                    const m = l[i].match(/^(\S+)\/(\S+) (\S+)(.*)$/);
                    if (!m) continue;
                    out.push({ repo: m[1], name: m[2], version: m[3], installed: /\[installed/i.test(m[4]), about: (l[i + 1] ?? "").trim() });
                }
                // The name you typed first, then names that contain it, then the rest; official ones before the AUR
                const rank = p => (p.name === q ? 0 : p.name.includes(q) ? 1 : 2) * 2 + (p.repo === "aur" ? 1 : 0);
                root.found = out.sort((a, b) => rank(a) - rank(b) || a.name.length - b.name.length).slice(0, 30);
                root.searching = false;
            }
        }
    }
    function safe(name: string): bool { return /^[a-z0-9@._+-]+$/.test(name); }
    function install(p): void {
        if (!safe(p.name)) return;
        run(p.repo === "aur" ? (helper + " -S --needed " + p.name) : ("sudo pacman -S --needed " + p.name), "Installing " + p.name);
    }

    // ---- Installed apps, and the package each comes from
    property var owners: ({})       // desktop id -> package
    function scanInstalled(): void { owner.running = true; }
    Process {
        id: owner
        command: ["sh", "-c", "pacman -Qo /usr/share/applications/*.desktop 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const o = {};
                const re = /applications\/(.+)\.desktop is owned by (\S+)/g;
                let m;
                while ((m = re.exec(text))) o[m[1]] = m[2];
                root.owners = o;
            }
        }
    }
    function remove(pkg: string): void { if (safe(pkg) && !needed.includes(pkg)) run("sudo pacman -Rns " + pkg, "Removing " + pkg); }

    // ---- The terminal that does the work
    property string doing: ""
    function run(cmd: string, what: string): void {
        if (term.running) return;
        doing = what;
        term.exec(["foot", "-c", Config.state + "/foot.ini", "-T", what, "sh", "-c", cmd + '; echo; printf "Done. Press Enter to close."; read _']);
    }
    Process {
        id: term
        onExited: { root.doing = ""; root.check(); root.scanInstalled(); if (root.query) root.search(root.query); }
    }
}
