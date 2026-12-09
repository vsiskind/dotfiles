import QtQuick
import qs
import qs.services
import qs.widgets

Item {
    implicitHeight: 60
    Column {
        x: 14
        anchors.verticalCenter: parent.verticalCenter
        Txt { text: System.hasBattery ? System.charge + "%" : Qt.formatDateTime(new Date(), "dddd"); font { family: "Inter Display"; pixelSize: 28; weight: 600; letterSpacing: -.8 } }
        Txt { text: System.batteryNote; quiet: true }
    }
    Row {
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        spacing: 8
        IconButton { icon: "gear_alt_fill"; label: "Settings"; onClicked: Ui.openSettings("") }
        IconButton { icon: "power"; label: "Power"; onClicked: Ui.toggleIsland("power") }
    }
}
