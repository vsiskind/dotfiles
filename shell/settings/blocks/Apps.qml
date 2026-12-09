// Find apps and install them, or remove the ones you have.
import QtQuick
import qs
import qs.services
import qs.widgets

Column {
    id: root
    width: parent?.width ?? 0
    property string arg: "find"     // "find" or "installed"
    Component.onCompleted: if (arg === "installed") Software.scanInstalled()

    // ---- Find
    Item {
        visible: root.arg === "find"
        width: root.width; height: 60
        Field {
            id: q
            anchors { left: parent.left; right: go.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
            placeholder: Software.helper ? "Search apps, including the AUR" : "Search apps"
            onAccepted: Software.search(text)
        }
        Btn { id: go; anchors { right: parent.right; verticalCenter: parent.verticalCenter } implicitHeight: 36; text: "Search"; onClicked: Software.search(q.text) }
    }
    Txt {
        visible: root.arg === "find" && (Software.searching || (Software.query.length > 1 && !Software.found.length))
        height: 40; verticalAlignment: Text.AlignVCenter
        text: Software.searching ? "Searching…" : "Nothing found for " + Software.query; quiet: true; font.pixelSize: 14
    }
    Repeater {
        model: root.arg === "find" ? Software.found : []
        Item {
            id: hit
            required property var modelData
            width: root.width; height: 58
            Rectangle { width: parent.width; height: 1; color: Theme.line }
            Column {
                anchors { left: parent.left; right: act.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                spacing: 2
                Txt { width: parent.width; text: hit.modelData.name + (hit.modelData.repo === "aur" ? "   AUR" : ""); font { pixelSize: 14; weight: 500 } }
                Txt { width: parent.width; text: hit.modelData.about; quiet: true; font.pixelSize: 13 }
            }
            Btn {
                id: act
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                implicitHeight: 32; on: false; base: Theme.c2
                text: hit.modelData.installed ? "Installed" : "Install"
                enabled: !hit.modelData.installed && !Software.busy
                opacity: enabled ? 1 : .5
                onClicked: Software.install(hit.modelData)
            }
        }
    }

    // ---- Installed
    Repeater {
        model: root.arg === "installed" ? Desk.apps.filter(e => Software.owners[e.id]) : []
        Item {
            id: app
            required property var modelData
            required property int index
            readonly property string pkg: Software.owners[modelData.id]
            readonly property bool needed: Software.needed.includes(pkg)
            width: root.width; height: 52
            Rectangle { visible: app.index > 0; width: parent.width; height: 1; color: Theme.line }
            AppIcon { id: ic; anchors.verticalCenter: parent.verticalCenter; size: 30; icon: app.modelData.icon }
            Txt { anchors { left: ic.right; leftMargin: 12; right: rm.left; rightMargin: 12; verticalCenter: parent.verticalCenter } text: app.modelData.name; font.pixelSize: 14 }
            Btn {
                id: rm
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                implicitHeight: 32; on: false; base: Theme.c2
                text: app.needed ? "Needed" : "Remove"
                enabled: !app.needed && !Software.busy
                opacity: enabled ? 1 : .5
                onClicked: Software.remove(app.pkg)
            }
        }
    }
    Item { width: 1; height: 10 }
}
