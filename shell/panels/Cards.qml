// Stacks the chosen cards. The notifications card takes the free space; without it, the last card sits at the bottom.
import QtQuick
import qs

Flickable {
    id: root
    property var names: []
    property bool live: true
    readonly property var files: ({ head: "Head", tiles: "Tiles", sliders: "Sliders", stats: "Stats", notes: "Notes", timer: "TimerCard", calendar: "Calendar", clock: "BigClock", note: "QuickNote" })
    contentHeight: Math.max(height, col.implicitHeight)
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    interactive: col.implicitHeight > height
    // Free space goes to one spot only
    property int rev: 0
    readonly property real fixed: {
        rev;
        let h = 0, n = 0;
        for (let i = 0; i < rep.count; i++) { const it = rep.itemAt(i); if (it) { n++; h += it.stretch ? 120 : it.implicitHeight; } }
        return h + Math.max(0, n - 1) * 8;
    }
    readonly property real spare: Math.max(0, height - fixed)
    readonly property bool hasNotes: names.includes("notes")

    Column {
        id: col
        width: root.width
        spacing: 8
        Repeater {
            id: rep
            model: root.names.filter(n => root.files[n])
            Item {
                id: cell
                required property string modelData
                required property int index
                readonly property bool stretch: modelData === "notes"
                readonly property bool push: !root.hasNotes && index > 0 && index === rep.count - 1
                width: col.width
                implicitHeight: card.item?.implicitHeight ?? 0
                onImplicitHeightChanged: root.rev++
                Component.onCompleted: root.rev++
                height: stretch ? 120 + root.spare : push ? implicitHeight + root.spare : implicitHeight
                Loader {
                    id: card
                    width: parent.width
                    y: cell.push ? root.spare : 0
                    height: cell.stretch ? cell.height : cell.implicitHeight
                    active: root.live
                    source: root.files[cell.modelData] + ".qml"
                }
            }
        }
    }
}
