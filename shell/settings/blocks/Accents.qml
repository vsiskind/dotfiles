import QtQuick
import qs
import qs.widgets

Row {
    visible: Config.o.accentFrom === "My choice"
    height: visible ? 64 : 0
    spacing: 10
    topPadding: 13
    Repeater {
        model: ["#58a6ff", "#2bb8a3", "#5dbb63", "#e0b23c", "#f08a4b", "#ef6a6a", "#e879a6"]
        Rectangle { required property string modelData; width: 38; height: 38; radius: 12; color: modelData; border { width: Config.o.accent === modelData ? 3 : 0; color: Theme.t } Accessible.role: Accessible.RadioButton; Accessible.name: "Accent " + modelData; MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.o.accent = parent.modelData } }
    }
    Field { width: 110; height: 38; placeholder: "#58a6ff"; text: Config.o.accent; onAccepted: if (/^#[0-9a-f]{6}$/i.test(text)) Config.o.accent = text }
}
