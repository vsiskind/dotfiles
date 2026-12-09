import QtQuick
import qs
import qs.widgets

Row {
    spacing: 10
    topPadding: 13; bottomPadding: 13
    Repeater {
        model: ["arch", "star_fill", "flame_fill", "bolt_fill", "moon_fill", "cloud_fill", "heart_fill", "suit_diamond_fill", "square_grid_2x2_fill", "sparkles"]
        Rectangle {
            required property string modelData
            readonly property bool on: Config.o.logo === modelData
            width: 38; height: 38; radius: 12; color: on ? Theme.a : Theme.c2
            Accessible.role: Accessible.RadioButton
            Accessible.name: modelData
            Icon { anchors.centerIn: parent; name: parent.modelData; size: 19; color: parent.on ? Theme.o : Theme.t }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.o.logo = parent.modelData }
        }
    }
    Field { width: 80; height: 38; placeholder: "Letter"; text: Config.o.logo === "letter" ? Config.o.letter : ""; onEdited: { Config.o.letter = text.trim().slice(0, 2); Config.o.logo = Config.o.letter ? "letter" : "arch"; } }
}
