import QtQuick
import Quickshell
import qs
import qs.services

Column {
    id: root
    property bool header: false
    Item {
        visible: root.header
        width: parent.width; height: 42
        Txt { x: 8; anchors.verticalCenter: parent.verticalCenter; text: "Wi-Fi"; font { pixelSize: 16; weight: 600 } }
        Toggle { visible: Net.managed; anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter } on: Net.wifi; label: "Wi-Fi"; onToggled: Net.setWifi(!on) }
    }
    ListRow { visible: !Net.managed; icon: "wifi"; text: "Choose a network"; note: Net.wifiNote; endIcon: "chevron_right"; onClicked: Net.openTool() }
    Txt { visible: Net.wifi && !Net.networks.length; x: 12; height: 46; verticalAlignment: Text.AlignVCenter; text: Net.device ? "Looking for networks" : "No Wi-Fi adapter found"; quiet: true; font.pixelSize: 14 }
    Repeater {
        model: ScriptModel { values: Net.wifi ? Net.networks : [] }
        Column {
            id: item
            required property var modelData
            width: root.width
            ListRow {
                icon: "wifi"; text: item.modelData.name; on: item.modelData.connected
                note: item.modelData.stateChanging ? "Connecting" : Net.failed === item.modelData.name ? "Wrong password" : item.modelData.connected ? "Connected" : item.modelData.known ? "Saved" : ""
                endIcon: !item.modelData.known && !Net.isOpen(item.modelData) ? "lock_fill" : ""
                onClicked: Net.pick(item.modelData)
            }
            Row {
                visible: Net.asking === item.modelData.name
                x: 4; height: 46; spacing: 8
                onVisibleChanged: if (visible) { pass.text = ""; pass.take(); }
                Field { id: pass; y: 5; width: root.width - join.width - 16; placeholder: "Password"; echoMode: TextInput.Password; onAccepted: join.clicked() }
                Btn { id: join; y: 5; text: "Connect"; onClicked: if (pass.text) Net.join(item.modelData, pass.text) }
            }
        }
    }
    Foot { visible: root.header; text: "Wi-Fi settings"; page: "Wi-Fi" }
}
