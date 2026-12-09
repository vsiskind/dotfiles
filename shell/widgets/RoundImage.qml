import QtQuick
import Quickshell.Widgets

ClippingRectangle {
    id: root
    property alias source: img.source
    property alias fillMode: img.fillMode
    color: "transparent"
    Image { id: img; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(root.width * 2, root.height * 2); visible: status === Image.Ready }
}
