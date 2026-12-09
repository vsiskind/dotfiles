import QtQuick
import qs
import qs.widgets

Rectangle {
    implicitHeight: 124
    radius: Theme.cardRadius
    color: Theme.c
    TextEdit {
        id: edit
        anchors { fill: parent; margins: 14 }
        clip: true
        color: Theme.t
        wrapMode: TextEdit.Wrap
        textFormat: TextEdit.PlainText
        selectByMouse: true
        selectionColor: Theme.a; selectedTextColor: Theme.o
        font { family: Theme.font; pixelSize: 14 }
        text: Config.o.note
        onActiveFocusChanged: if (!activeFocus) Config.o.note = text
        Component.onDestruction: Config.o.note = text
        Accessible.name: "Quick note"
    }
    Txt { x: 14; y: 14; visible: !edit.text; text: "Quick note"; quiet: true; font.pixelSize: 14 }
}
