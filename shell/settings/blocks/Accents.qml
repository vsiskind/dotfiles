import QtQuick
import qs
import qs.widgets

// Wallpaper: the accents it offers, best first. My choice: a few presets or any hex color.
Row {
    readonly property bool own: Config.o.accentFrom === "My choice"
    visible: own || Theme.choices.length > 1
    height: visible ? 64 : 0
    spacing: 10
    topPadding: 13
    Repeater {
        model: parent.own ? ["#58a6ff", "#2bb8a3", "#5dbb63", "#e0b23c", "#f08a4b", "#ef6a6a", "#e879a6"] : Theme.choices
        Rectangle {
            required property string modelData
            required property int index
            readonly property bool on: parent.own ? Config.o.accent === modelData : Config.o.accentPick === index
            width: 38; height: 38; radius: 12; color: modelData
            border { width: on ? 3 : 0; color: Theme.t }
            Accessible.role: Accessible.RadioButton
            Accessible.name: "Accent " + modelData
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (parent.parent.own) Config.o.accent = parent.modelData; else Config.o.accentPick = parent.index }
        }
    }
    Field { visible: parent.own; width: 110; height: 38; placeholder: "#58a6ff"; text: Config.o.accent; onAccepted: if (/^#[0-9a-f]{6}$/i.test(text)) Config.o.accent = text }
}
