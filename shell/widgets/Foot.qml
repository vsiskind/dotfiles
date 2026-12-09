// The last line of an island menu: opens the matching Settings page.
import QtQuick
import qs

Column {
    id: root
    property alias text: row.text
    property string page
    width: parent?.width ?? 0
    topPadding: 6
    Rectangle { width: parent.width; height: 1; color: Theme.line }
    Item { width: 1; height: 6 }
    ListRow { id: row; icon: "gear_alt_fill"; onClicked: Ui.openSettings(root.page) }
}
