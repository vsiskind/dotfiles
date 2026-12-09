// The lock screen. Uses the normal Linux password check.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.services
import qs.widgets

Scope {
    id: root
    property string password: ""
    property string message: ""
    property bool checking: pam.active

    function attempt(text: string): void {
        if (!text || pam.active) return;
        password = text; message = "";
        if (!pam.start()) message = "Password check could not start";
    }
    // Remembered outside the shell, so a crash while locked comes back locked.
    FileView { id: memo; path: Quickshell.env("XDG_RUNTIME_DIR") + "/rice-locked"; blockLoading: true; blockWrites: true; printErrors: false }
    Component.onCompleted: if (memo.text().trim() === "1") Ui.locked = true
    Connections { target: Ui; function onLockedChanged() { memo.setText(Ui.locked ? "1" : "0"); } }

    PamContext {
        id: pam
        configDirectory: Quickshell.shellPath("assets/pam")
        config: "rice"
        onPamMessage: if (responseRequired) respond(root.password)
        onCompleted: result => {
            root.password = "";
            if (result === PamResult.Success) { root.message = ""; Ui.locked = false; }
            else root.message = "Wrong password";
        }
        onError: { root.password = ""; root.message = "Password check failed"; }
    }

    WlSessionLock {
        locked: Ui.locked
        WlSessionLockSurface {
            id: surf
            color: Theme.p
            Image { anchors.fill: parent; source: "file://" + Desk.wallpaper; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(surf.width, surf.height) }
            Rectangle { anchors.fill: parent; color: Qt.rgba(.02, .03, .07, .24) }
            SystemClock { id: clock; precision: SystemClock.Minutes }
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * .17
                Txt { visible: Config.o.lockDate; anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "dddd, MMMM d"); color: "white"; font { pixelSize: 22; weight: 500 } }
                Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "h:mm"); color: "white"; font { family: "Inter Display"; pixelSize: Config.o.lockSize; weight: Config.o.lockWeight; letterSpacing: -Config.o.lockSize * .05 } }
            }
            Column {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: parent.height * .16 }
                spacing: 12
                Rectangle {
                    id: pill
                    width: 248; height: 46; radius: 23; color: Theme.p
                    anchors.horizontalCenter: parent.horizontalCenter
                    TextInput {
                        id: input
                        anchors { fill: parent; leftMargin: 20; rightMargin: 20 }
                        horizontalAlignment: TextInput.AlignHCenter; verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "•"
                        clip: true
                        focus: true
                        color: Theme.t
                        font { family: Theme.font; pixelSize: 16 }
                        readOnly: root.checking
                        Accessible.name: "Password"
                        Keys.onEscapePressed: text = ""
                        onAccepted: { root.attempt(text); text = ""; }
                        onTextChanged: if (text) root.message = ""
                        Component.onCompleted: forceActiveFocus()
                    }
                    Txt { anchors.centerIn: parent; visible: !input.text; text: root.checking ? "Checking" : root.message || "Password"; color: root.message ? Theme.danger : Theme.m; font.pixelSize: 14 }
                    SequentialAnimation {
                        id: shake
                        loops: 2
                        NumberAnimation { target: pill; property: "anchors.horizontalCenterOffset"; to: 8; duration: 50 }
                        NumberAnimation { target: pill; property: "anchors.horizontalCenterOffset"; to: -8; duration: 70 }
                        NumberAnimation { target: pill; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
                    }
                    Connections { target: root; function onMessageChanged() { if (root.message && Theme.k > 0) shake.restart(); } }
                }
                Txt { anchors.horizontalCenter: parent.horizontalCenter; text: (System.hasBattery ? System.charge + "%   " : "") + Desk.layoutShort; color: "white"; opacity: .85 }
            }
        }
    }
}
