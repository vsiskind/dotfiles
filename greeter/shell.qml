// The login screen: the lock screen's look, run by greetd before anyone is logged in.
// install.sh copies this to /var/lib/rice-greeter; rice-theme keeps the wallpaper and colors there current.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd

ShellRoot {
    id: root
    readonly property string dir: Quickshell.shellDir
    property string password: ""
    property string message: ""
    readonly property bool checking: Greetd.state !== GreetdState.Inactive

    FileView {
        path: root.dir + "/greeter.json"; blockLoading: true; printErrors: false
        adapter: JsonAdapter { id: who; property string user: ""; property string name: ""; property string session: "" }
    }
    FileView {
        path: root.dir + "/colors.json"; blockLoading: true; printErrors: false
        adapter: JsonAdapter { id: c; property string p: "#111318"; property string t: "#e2e2e9"; property string m: "#a9abb4"; property string a: "#b0c8f7" }
    }
    // Keyboard languages: yours from Settings (rice-theme copies them here), and the one the start script gave cage
    FileView { id: layoutsFile; path: root.dir + "/layouts"; blockLoading: true; printErrors: false }
    FileView { id: nowFile; path: "/tmp/rice-greeter/layout"; blockLoading: true; printErrors: false }
    FileView { id: nextFile; path: "/tmp/rice-greeter/next"; blockWrites: true; printErrors: false }
    readonly property var layouts: (layoutsFile.text().trim() || "us").split(",")
    readonly property string layout: nowFile.text().trim() || layouts[0]
    // cage can't change language while running, so the start script opens the login screen again with the next one
    function nextLayout(): void {
        if (checking) return;
        nextFile.setText(layouts[(layouts.indexOf(layout) + 1) % layouts.length]);
        Qt.quit();
    }

    function attempt(text: string): void {
        if (!text || checking) return;
        password = text; message = "";
        Greetd.createSession(who.user);
    }
    Connections {
        target: Greetd
        function onAuthMessage(msg, error, responseRequired, echo) {
            if (responseRequired) { Greetd.respond(root.password); root.password = ""; }
            else if (error) root.message = msg;
        }
        function onReadyToLaunch() { Greetd.launch([who.session]); }
        function onAuthFailure(msg) { root.password = ""; root.message = "Wrong password"; }
        function onError(e) { root.password = ""; root.message = "Could not log in"; Greetd.cancelSession(); }
    }

    FloatingWindow {
        id: win
        color: c.p
        Image { anchors.fill: parent; source: "file://" + root.dir + "/wallpaper.jpg"; fillMode: Image.PreserveAspectCrop; asynchronous: true }
        Rectangle { anchors.fill: parent; color: Qt.rgba(.02, .03, .07, .24) }
        SystemClock { id: clock; precision: SystemClock.Minutes }
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * .17
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "dddd, MMMM d"); color: "white"; font { family: "Inter"; pixelSize: 22; weight: 500 } }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "h:mm"); color: "white"; font { family: "Inter Display"; pixelSize: 120; weight: 600; letterSpacing: -6 } }
        }
        Column {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: parent.height * .16 }
            spacing: 14
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: who.name || who.user; color: "white"; font { family: "Inter"; pixelSize: 17; weight: 600 } }
            Rectangle {
                id: pill
                width: 248; height: 46; radius: 23; color: c.p
                anchors.horizontalCenter: parent.horizontalCenter
                TextInput {
                    id: input
                    anchors { fill: parent; leftMargin: 20; rightMargin: 20 }
                    horizontalAlignment: TextInput.AlignHCenter; verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password; passwordCharacter: "•"
                    clip: true; focus: true
                    color: c.t; selectionColor: c.a
                    font { family: "Inter"; pixelSize: 16 }
                    readOnly: root.checking
                    Accessible.name: "Password"
                    Keys.onEscapePressed: text = ""
                    onAccepted: { root.attempt(text); text = ""; }
                    onTextChanged: if (text) root.message = ""
                    Component.onCompleted: forceActiveFocus()
                }
                Text { anchors.centerIn: parent; visible: !input.text; text: root.checking ? "Logging in" : root.message || "Password"; color: root.message ? "#ff6b61" : c.m; font { family: "Inter"; pixelSize: 14 } }
                SequentialAnimation {
                    id: shake
                    loops: 2
                    NumberAnimation { target: pill; property: "anchors.horizontalCenterOffset"; to: 8; duration: 50 }
                    NumberAnimation { target: pill; property: "anchors.horizontalCenterOffset"; to: -8; duration: 70 }
                    NumberAnimation { target: pill; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
                }
                Connections { target: root; function onMessageChanged() { if (root.message) shake.restart(); } }
            }
        }
        // Keyboard language, restart and shut down, quietly in the corner
        Row {
            anchors { right: parent.right; bottom: parent.bottom; margins: 24 }
            spacing: 8
            Repeater {
                model: (root.layouts.length > 1 ? [[root.layout.toUpperCase(), ""]] : []).concat([["Restart", "reboot"], ["Shut down", "poweroff"]])
                Rectangle {
                    required property var modelData
                    width: label.width + 28; height: 34; radius: 17
                    color: area.containsMouse ? Qt.rgba(1, 1, 1, .22) : Qt.rgba(1, 1, 1, .12)
                    Behavior on color { ColorAnimation { duration: 120 } }
                    Text { id: label; anchors.centerIn: parent; text: parent.modelData[0]; color: "white"; font { family: "Inter"; pixelSize: 13; weight: 500 } }
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData[1] ? modelData[0] : "Keyboard " + modelData[0] + ", switch language"
                    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.modelData[1] ? Quickshell.execDetached(["systemctl", parent.modelData[1]]) : root.nextLayout() }
                }
            }
        }
    }
}
