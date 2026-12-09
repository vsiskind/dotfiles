import QtQuick
import Quickshell
import qs
import qs.widgets

Rectangle {
    implicitHeight: 100
    radius: Theme.cardRadius
    color: Theme.c
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Txt { anchors.centerIn: parent; text: Qt.formatDateTime(clock.date, "h:mm"); font { family: "Inter Display"; pixelSize: 56; weight: 600; letterSpacing: -2 } }
}
