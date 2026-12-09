import QtQuick
import qs

Rectangle {
    id: root
    property alias text: input.text
    property alias input: input
    property string placeholder
    property alias echoMode: input.echoMode
    property alias horizontalAlignment: input.horizontalAlignment
    signal accepted
    signal edited
    implicitHeight: 36; implicitWidth: 140
    radius: 12
    color: Theme.c2
    border { width: input.activeFocus ? 2 : 0; color: Theme.a }
    function take() { input.forceActiveFocus(); }
    TextInput {
        id: input
        anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        color: Theme.t
        selectionColor: Theme.a; selectedTextColor: Theme.o
        selectByMouse: true
        activeFocusOnTab: true
        font { family: Theme.font; pixelSize: 14 }
        Accessible.name: root.placeholder
        onAccepted: root.accepted()
        onTextEdited: root.edited()
    }
    Txt { anchors.fill: input; verticalAlignment: Text.AlignVCenter; horizontalAlignment: input.horizontalAlignment; visible: !input.text; text: root.placeholder; quiet: true; font.pixelSize: 14 }
}
