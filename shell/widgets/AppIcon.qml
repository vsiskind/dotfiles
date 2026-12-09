import QtQuick
import qs
import qs.services

Item {
    id: root
    property string icon
    property string source: Desk.icon(icon)
    property int size: 32
    implicitWidth: size; implicitHeight: size
    Image {
        anchors.fill: parent
        source: root.source
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        mipmap: true
    }
    Rectangle { visible: !root.source; anchors.fill: parent; radius: width * .235; color: Theme.c2; Icon { anchors.centerIn: parent; name: "app_fill"; size: root.size * .5; color: Theme.m } }
    Rectangle { visible: root.source.includes("/rice/icons/"); anchors.fill: parent; radius: width * .235; color: "transparent"; border { width: 1; color: Qt.rgba(1, 1, 1, .1) } }
}
