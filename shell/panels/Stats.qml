import QtQuick
import qs
import qs.services
import qs.widgets

Rectangle {
    implicitHeight: col.implicitHeight + 28
    radius: Theme.cardRadius
    color: Theme.c
    Column {
        id: col
        x: 14; y: 14; width: parent.width - 28
        spacing: 16
        Repeater {
            model: [["Processor", System.cpu, Math.round(System.cpu * 100) + "%"], ["Memory", System.memUsed / System.memTotal, System.gb(System.memUsed) + " of " + System.gb(System.memTotal) + " GB"], ["Storage", System.diskUsed / System.diskTotal, System.gb(System.diskUsed) + " of " + System.gb(System.diskTotal) + " GB"]]
            Column {
                id: met
                required property var modelData
                width: col.width
                spacing: 6
                Item {
                    width: parent.width; height: name.implicitHeight
                    Txt { id: name; text: met.modelData[0]; font.weight: 600 }
                    Txt { anchors.right: parent.right; text: met.modelData[2]; quiet: true; font.features: ({ tnum: 1 }) }
                }
                Meter { width: parent.width; value: met.modelData[1] }
            }
        }
    }
}
