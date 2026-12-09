import QtQuick
import qs
import qs.services
import qs.widgets

Column {
    id: root
    spacing: 8
    Slide { width: parent.width; thick: true; icon: "sun_max_fill"; label: "Brightness"; value: System.brightness; onMoved: v => System.setBrightness(v) }
    Row {
        spacing: 8
        Slide { width: root.width - 58; thick: true; icon: System.muted || !System.volume ? "speaker_slash_fill" : "speaker_2_fill"; label: "Volume"; value: System.muted ? 0 : System.volume; onMoved: v => System.setVolume(v) }
        IconButton { width: 50; height: 50; radius: Theme.cardRadius; icon: "chevron_right"; iconSize: 14; label: "Sound options"; onClicked: Ui.toggleIsland("sound") }
    }
}
