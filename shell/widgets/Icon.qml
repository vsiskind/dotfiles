// One symbol. Mostly from the Apple-style icon font; a few are drawn.
import QtQuick
import QtQuick.Shapes
import qs

Item {
    id: root
    property string name
    property int size: 18
    property color color: Theme.t
    readonly property var path: Theme.paths[name] ?? null
    implicitWidth: size
    implicitHeight: size

    Text {
        visible: !root.path
        anchors.centerIn: parent
        text: root.name
        color: root.color
        font.family: Theme.iconFont
        font.pixelSize: root.size
        textFormat: Text.PlainText
    }
    Loader {
        active: !!root.path
        anchors.centerIn: parent
        sourceComponent: Shape {
            width: root.path[0]; height: root.path[0]
            scale: root.size / root.path[0]
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: root.path[2] ? root.color : "transparent"
                strokeWidth: root.path[2] || -1
                fillColor: root.path[2] ? "transparent" : root.color
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: root.path[1] }
            }
        }
    }
}
