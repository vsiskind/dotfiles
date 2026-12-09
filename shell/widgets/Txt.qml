import QtQuick
import qs

Text {
    property bool quiet: false
    color: quiet ? Theme.m : Theme.t
    font.family: Theme.font
    font.pixelSize: 13
    elide: Text.ElideRight
    textFormat: Text.PlainText
}
