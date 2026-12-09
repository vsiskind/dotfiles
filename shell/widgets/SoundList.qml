import QtQuick
import Quickshell
import qs
import qs.services

Column {
    id: root
    property bool header: false
    Txt { visible: root.header; x: 8; height: 42; verticalAlignment: Text.AlignVCenter; text: "Sound"; font { pixelSize: 16; weight: 600 } }
    Repeater {
        model: ScriptModel { values: System.outputs }
        ListRow {
            required property var modelData
            width: root.width
            icon: /head/i.test(System.nodeName(modelData)) ? "headphones" : "speaker_2_fill"; text: System.nodeName(modelData)
            on: modelData === System.sink; endIcon: on ? "checkmark_alt" : ""
            onClicked: System.setOutput(modelData)
        }
    }
    Txt { visible: !System.outputs.length; x: 12; height: 46; verticalAlignment: Text.AlignVCenter; text: "No speakers found"; quiet: true; font.pixelSize: 14 }
    ListRow { icon: System.micOn ? "mic_fill" : "mic_slash_fill"; text: "Microphone"; onClicked: System.toggleMic(); Toggle { on: System.micOn; label: "Microphone"; onToggled: System.toggleMic() } }
    Foot { visible: root.header; text: "Sound settings"; page: "Sound" }
}
