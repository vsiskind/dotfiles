import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.widgets

Column {
    id: root
    width: parent?.width ?? 0
    property string note: ""
    property bool sure: false
    readonly property string path: Config.home + "/Documents/my-desktop.json"
    FileView { id: out; path: root.path; printErrors: false; onSaved: root.note = "Saved to Documents/my-desktop.json"; onSaveFailed: root.note = "Could not save. Is there a Documents folder?" }
    FileView { id: load; printErrors: false; onLoaded: root.note = Config.importJson(text()) ? "Settings loaded." : "That file isn't a settings backup."; onLoadFailed: root.note = "No Documents/my-desktop.json found." }
    Repeater {
        model: [["Save all settings to a file", "Export"], ["Load settings from Documents/my-desktop.json", "Import"], ["Put everything back to the start", "Reset"]]
        Item {
            id: row
            required property var modelData
            required property int index
            width: root.width; height: 52
            Rectangle { visible: row.index > 0; width: parent.width; height: 1; color: Theme.line }
            Txt { anchors.verticalCenter: parent.verticalCenter; text: row.modelData[0]; font.pixelSize: 14 }
            Btn {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                implicitHeight: 34
                on: row.index === 2 && root.sure
                base: Theme.c2
                text: row.index === 2 && root.sure ? "Click again to reset" : row.modelData[1]
                onClicked: {
                    root.note = "";
                    if (row.index === 0) out.setText(Config.exportJson() + "\n");
                    else if (row.index === 1) { load.path = ""; load.path = root.path; }
                    else if (!root.sure) { root.sure = true; return; }
                    else { Config.reset(); root.note = "Everything is back to the start."; }
                    root.sure = false;
                }
            }
        }
    }
    Txt { visible: !!root.note; height: 36; text: root.note; color: Theme.a }
}
