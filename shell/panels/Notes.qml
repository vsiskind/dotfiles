import QtQuick
import Quickshell
import qs
import qs.services
import qs.widgets

Item {
    id: root
    implicitHeight: 120
    Txt { x: 14; height: 40; verticalAlignment: Text.AlignVCenter; text: "Notifications"; font { pixelSize: 15; weight: 600 } }
    Btn { visible: Desk.notes.values.length > 0; anchors { right: parent.right; rightMargin: 2 } y: 4; implicitHeight: 32; on: false; base: "transparent"; text: "Clear"; onClicked: Desk.clearNotes() }
    Txt { visible: !Desk.notes.values.length; x: 14; y: 44; text: "No notifications"; quiet: true }
    ListView {
        id: list
        anchors { fill: parent; topMargin: 40 }
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: [...Desk.notes.values].reverse() }
        delegate: Rectangle {
            id: card
            required property var modelData
            width: list.width
            height: Math.max(62, body.implicitHeight + 24)
            radius: Theme.cardRadius
            color: area.containsMouse ? Theme.c2 : Theme.c
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { const a = card.modelData.actions.find(x => x.identifier === "default"); if (a) a.invoke(); card.modelData.dismiss(); } }
            AppIcon { x: 14; y: 12; size: 38; source: Desk.noteIcon(card.modelData) }
            Column {
                id: body
                x: 66; width: parent.width - 66 - 40
                anchors.verticalCenter: parent.verticalCenter
                Txt { width: parent.width; text: card.modelData.summary; font.weight: 600 }
                Txt { width: parent.width; visible: !!text; text: card.modelData.body.replace(/<[^>]*>/g, ""); quiet: true; wrapMode: Text.Wrap; maximumLineCount: 3 }
            }
            IconButton { visible: area.containsMouse || hovered; readonly property bool hovered: x.hovered; HoverHandler { id: x } anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } width: 28; height: 28; base: "transparent"; icon: "xmark"; iconSize: 12; label: "Dismiss"; onClicked: card.modelData.dismiss() }
        }
    }
}
