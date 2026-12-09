// Dim, lock and sleep when nobody is there.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

Scope {
    property int before: -1
    IdleMonitor {
        enabled: !System.awake
        timeout: Config.o.dimMinutes * 60
        onIsIdleChanged: {
            if (isIdle && before < 0 && System.brightness > 15) { before = System.brightness; System.setBrightness(10); }
            else if (!isIdle && before >= 0) { System.setBrightness(before); before = -1; }
        }
    }
    IdleMonitor {
        enabled: !System.awake
        timeout: Config.o.sleepMinutes * 60
        onIsIdleChanged: if (isIdle) { Ui.lock(); if (!System.charging && System.hasBattery) sleep.start(); }
    }
    Timer { id: sleep; interval: 1500; onTriggered: Quickshell.execDetached(["systemctl", "suspend"]) }
}
