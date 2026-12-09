import QtQuick
import qs
import qs.services

Column {
    id: root
    readonly property bool video: Config.o.capType === "Video"
    readonly property bool area: Config.o.capMode === "Area"
    readonly property rect full: Qt.rect(0, 0, Capture.sw, Capture.sh)
    spacing: 10
    Keys.onReturnPressed: if (Config.o.capMode !== "Window") Capture.start(area ? Capture.area : full)
    Item {
        width: parent.width; height: 62
        Row {
            spacing: 8
            Repeater {
                model: [["Screen", "desktopcomputer"], ["Window", "macwindow"], ["Area", "viewfinder"]]
                Rectangle {
                    id: mode
                    required property var modelData
                    readonly property bool on: Config.o.capMode === modelData[0]
                    width: 84; height: 62; radius: 14
                    color: on ? Theme.a : modeArea.containsMouse ? Theme.c2 : Theme.c
                    Behavior on color { ColorAnimation { duration: Theme.t1 } }
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData[0]
                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        Icon { anchors.horizontalCenter: parent.horizontalCenter; name: mode.modelData[1]; size: 21; color: mode.on ? Theme.o : Theme.t }
                        Txt { text: mode.modelData[0]; color: mode.on ? Theme.o : Theme.t }
                    }
                    MouseArea { id: modeArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Config.o.capMode = mode.modelData[0] }
                }
            }
        }
        Segmented { anchors { right: parent.right; verticalCenter: parent.verticalCenter } base: Theme.c; options: ["Photo", "Video"]; value: Config.o.capType; onPicked: v => Config.o.capType = v }
    }
    Item {
        width: parent.width; height: 36
        Row {
            spacing: 8
            Btn { on: false; icon: "timer"; text: Config.o.capDelay ? Config.o.capDelay + " seconds" : "No delay"; onClicked: Config.o.capDelay = ({ 0: 3, 3: 10 })[Config.o.capDelay] ?? 0 }
            Btn { visible: !root.video; on: Config.o.capPointer; icon: "cursor_rays"; text: "Pointer"; onClicked: Config.flip("capPointer") }
            Btn { visible: root.video; on: Config.o.capAudio; icon: "speaker_2_fill"; text: "Sound"; onClicked: Config.flip("capAudio") }
        }
        Btn { visible: Config.o.capMode !== "Window"; anchors.right: parent.right; text: root.video ? "Record" : "Take screenshot"; onClicked: Capture.start(root.area ? Capture.area : root.full) }
        Txt { visible: Config.o.capMode === "Window"; anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: Capture.windows.length ? "Click a window" : "No windows open"; quiet: true }
    }
    Item {
        visible: root.area
        width: parent.width; height: 36
        Segmented { base: Theme.c; options: Object.keys(Capture.ratios); value: Config.o.capRatio; onPicked: v => { Config.o.capRatio = v; Capture.setArea(Capture.area.x, Capture.area.y, Capture.area.width, Capture.area.height); } }
        Row {
            anchors.right: parent.right
            spacing: 8
            Field { width: 68; color: Theme.c; horizontalAlignment: TextInput.AlignHCenter; text: Math.round(Capture.area.width); onAccepted: Capture.setArea(Capture.area.x, Capture.area.y, parseInt(text) || Capture.area.width, Capture.area.height) }
            Txt { anchors.verticalCenter: parent.verticalCenter; text: "by"; quiet: true }
            Field { width: 68; color: Theme.c; horizontalAlignment: TextInput.AlignHCenter; text: Math.round(Capture.area.height); onAccepted: { const h = parseInt(text) || Capture.area.height, q = Capture.ratios[Config.o.capRatio]; Capture.setArea(Capture.area.x, Capture.area.y, q ? h * q : Capture.area.width, h); } }
        }
    }
}
