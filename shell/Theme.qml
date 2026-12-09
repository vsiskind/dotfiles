pragma Singleton
// Colors (written by bin/rice-theme from the wallpaper), sizes and motion. Every widget reads from here.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    // a: accent, o: text on accent, p: panel, c: card, c2: raised, t: text, m: quiet text
    readonly property color a: colors.a
    readonly property var choices: colors.choices
    readonly property color o: colors.o
    readonly property color p: colors.p
    readonly property color c: colors.c
    readonly property color c2: colors.c2
    readonly property color t: colors.t
    readonly property color m: colors.m
    readonly property bool dark: p.hslLightness < 0.5
    readonly property color line: dark ? Qt.rgba(1, 1, 1, .08) : Qt.rgba(0, 0, 0, .09)
    readonly property color danger: dark ? "#ff6b61" : "#c4261d"

    readonly property string font: Config.o.font === "Mono" ? mono : "Inter"
    readonly property string mono: "JetBrains Mono"
    readonly property string iconFont: f7.name

    readonly property int radius: Config.o.radius
    readonly property int panelRadius: radius + 14
    readonly property int cardRadius: radius + 4

    // Three lengths and two curves for everything that moves.
    readonly property real k: Config.o.motion === "Off" ? 0 : 100 / Math.max(25, Config.o.speed)
    readonly property int t1: 120 * k
    readonly property int t2: 220 * k
    readonly property int t3: 360 * k
    readonly property var ease: [.2, .9, .25, 1, 1, 1]
    readonly property var spring: Config.o.motion === "Lively" ? [.22, 1.14, .36, 1, 1, 1] : ease

    function mix(x: color, y: color, n: real): color { return Qt.rgba(x.r + (y.r - x.r) * n, x.g + (y.g - x.g) * n, x.b + (y.b - x.b) * n, 1); }

    // Drawn shapes the icon font lacks: [view size, svg path, stroke width (0 = filled)]
    readonly property var paths: ({
        bluetooth: [56, "M17 18.5 L38.5 38 L28 47.5 V8.5 L38.5 18 L17 37.5", 4],
        arch: [24, "M12,2C11.11,4.18 10.57,5.61 9.58,7.73C10.19,8.37 10.93,9.12 12.14,9.97C10.84,9.43 9.95,8.9 9.29,8.34C8,11 6.03,14.75 2,22C5.17,20.17 7.63,19.04 9.92,18.61C9.82,18.19 9.76,17.73 9.77,17.25V17.15C9.82,15.12 10.88,13.56 12.13,13.67C13.38,13.77 14.35,15.5 14.3,17.54C14.29,17.92 14.25,18.29 14.18,18.63C16.44,19.07 18.87,20.19 22,22C21.38,20.86 20.83,19.84 20.31,18.87C19.5,18.23 18.61,17.39 16.85,16.5C18.06,16.8 18.93,17.16 19.61,17.57C14.26,7.62 13.83,6.3 12,2Z", 0]
    })

    FontLoader { id: f7; source: Quickshell.shellPath("assets/fonts/Framework7Icons-Regular.ttf") }

    FileView {
        path: Config.state + "/colors.json"
        watchChanges: true
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter {
            id: colors
            property string a: "#b0c8f7"
            property string o: "#16294a"
            property string p: "#111318"
            property string c: "#1c1f26"
            property string c2: "#2a2e38"
            property string t: "#eceef3"
            property string m: "#a2a7b3"
            property var choices: []     // accents the wallpaper offers
        }
    }
}
