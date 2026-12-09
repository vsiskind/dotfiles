import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services
import qs.widgets

Column {
    id: root
    width: parent?.width ?? 0
    property var now: ({})
    readonly property var kinds: [
        ["Web", "WebBrowser", ["x-scheme-handler/http", "x-scheme-handler/https", "text/html"]], ["Files", "FileManager", ["inode/directory"]], ["Text", "TextEditor", ["text/plain"]],
        ["Pictures", "Viewer", ["image/png", "image/jpeg", "image/webp", "image/gif"]], ["Documents", "Viewer", ["application/pdf"]], ["Video", "Video", ["video/mp4", "video/x-matroska", "video/webm"]]]
    Process {
        running: true
        command: ["sh", "-c", 'for m in "$@"; do echo "$m=$(xdg-mime query default "$m")"; done', "sh", ...root.kinds.map(k => k[2][0])]
        stdout: StdioCollector { onStreamFinished: { const o = {}; for (const l of text.trim().split("\n")) { const i = l.indexOf("="); o[l.slice(0, i)] = l.slice(i + 1).replace(/\.desktop$/, ""); } root.now = o; } }
    }
    Repeater {
        model: root.kinds
        Item {
            id: row
            required property var modelData
            required property int index
            readonly property var apps: Desk.apps.filter(a => a.categories.includes(modelData[1])).slice(0, 4)
            width: root.width; height: 56
            Rectangle { visible: row.index > 0; width: parent.width; height: 1; color: Theme.line }
            Txt { anchors.verticalCenter: parent.verticalCenter; text: row.modelData[0]; font.pixelSize: 14 }
            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 6
                Txt { visible: !row.apps.length; text: "No app installed"; quiet: true }
                Repeater {
                    model: row.apps
                    Btn { required property var modelData; implicitHeight: 32; base: Theme.c2; on: root.now[row.modelData[2][0]] === modelData.id; text: modelData.name; onClicked: { const o = Object.assign({}, root.now); for (const m of row.modelData[2]) o[m] = modelData.id; root.now = o; Quickshell.execDetached(["xdg-mime", "default", modelData.id + ".desktop", ...row.modelData[2]]); } }
                }
            }
        }
    }
}
