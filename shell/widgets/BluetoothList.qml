import QtQuick
import Quickshell
import qs
import qs.services

Column {
    id: root
    property bool header: false
    Item {
        width: parent.width; height: 42
        Txt { x: root.header ? 8 : 0; anchors.verticalCenter: parent.verticalCenter; text: "Bluetooth"; font { pixelSize: root.header ? 16 : 14; weight: root.header ? 600 : 400 } }
        Toggle { anchors { right: parent.right; rightMargin: root.header ? 4 : 0; verticalCenter: parent.verticalCenter } on: Net.bt; label: "Bluetooth"; onToggled: Net.setBt(!Net.bt) }
    }
    Txt { visible: !!Net.btError || !Net.adapter || (Net.bt && !Net.devices.length); x: 12; height: 46; verticalAlignment: Text.AlignVCenter; text: Net.btError || Net.adapter ? Net.btError || "Looking for devices" : "No Bluetooth adapter found"; quiet: true; font.pixelSize: 14 }
    Repeater {
        model: ScriptModel { values: Net.bt ? Net.devices : [] }
        ListRow {
            required property var modelData
            width: root.width
            icon: Net.deviceIcon(modelData); text: modelData.name; on: modelData.connected; note: Net.deviceNote(modelData)
            onClicked: Net.pickDevice(modelData)
        }
    }
    Foot { visible: root.header; text: "Bluetooth settings"; page: "Bluetooth" }
}
