import QtQuick
import QtQuick.Shapes
import qs
import qs.services
import qs.widgets

Rectangle {
    implicitHeight: 124
    radius: Theme.cardRadius
    color: Theme.c
    Item {
        id: ring
        x: 14; y: 14; width: 96; height: 96
        readonly property real share: Desk.total ? Desk.remaining / Desk.total : 0
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath { strokeColor: Theme.c2; strokeWidth: 7; fillColor: "transparent"; PathAngleArc { centerX: 48; centerY: 48; radiusX: 43; radiusY: 43; startAngle: 0; sweepAngle: 360 } }
            ShapePath { strokeColor: ring.share > 0 ? Theme.a : "transparent"; strokeWidth: 7; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: 48; centerY: 48; radiusX: 43; radiusY: 43; startAngle: -90; sweepAngle: 360 * ring.share } }
        }
        Txt { anchors.centerIn: parent; text: System.clock(Desk.remaining); font { pixelSize: 19; weight: 600; features: ({ tnum: 1 }) } }
    }
    Column {
        anchors { left: ring.right; leftMargin: 16; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        spacing: 12
        Row {
            spacing: 6
            Repeater {
                model: [5, 15, 25]
                Rectangle {
                    required property int modelData
                    readonly property bool on: Desk.total === modelData * 60
                    width: n.implicitWidth + 26; height: 32; radius: 16
                    color: on ? Theme.t : Theme.c2
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData + " minutes"
                    Txt { id: n; anchors.centerIn: parent; text: parent.modelData; color: parent.on ? Theme.p : Theme.t }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Desk.setTimer(parent.modelData) }
                }
            }
        }
        Row {
            spacing: 8
            Btn { width: 124; height: 40; text: Desk.timing ? "Pause" : !Desk.remaining ? "Done" : Desk.remaining < Desk.total ? "Resume" : "Start"; onClicked: Desk.toggleTimer() }
            IconButton { width: 40; height: 40; base: Theme.c2; icon: "arrow_counterclockwise"; label: "Reset timer"; onClicked: Desk.setTimer(Desk.total / 60) }
        }
    }
}
