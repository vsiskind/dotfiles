import QtQuick
import qs
import qs.services
import qs.widgets

Flow {
    id: root
    width: parent?.width ?? 0
    spacing: 14
    topPadding: 14; bottomPadding: 14
    Component.onCompleted: Desk.scanWallpapers()
    Repeater {
        model: Desk.wallpapers
        Rectangle {
            id: w
            required property string modelData
            readonly property bool on: modelData === Desk.wallpaper
            width: (root.width - 42) / 4; height: 88; radius: 17
            color: "transparent"
            border { width: on ? 3 : 0; color: Theme.a }
            RoundImage { anchors { fill: parent; margins: w.on ? 5 : 0 } radius: w.on ? 12 : 14; source: "file://" + (Desk.thumbs[w.modelData] ?? w.modelData) }
            Accessible.role: Accessible.RadioButton
            Accessible.name: modelData.split("/").pop()
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Desk.setWallpaper(w.modelData) }
        }
    }
    Txt { width: root.width; text: "Add your own pictures to Pictures/Wallpapers."; quiet: true }
}
