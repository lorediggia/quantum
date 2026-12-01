pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.core

Singleton {
    id: root
    readonly property bool low: Power.hasBattery && !Power.charging && Power.percent <= 10
    readonly property bool active: Cfg.caffeine && !low
    readonly property string icon: active ? "󰅶" : "󰛊"

    Process { running: root.active; command: ["systemd-inhibit", "--what=idle", "--who=caffeine", "--why=keep awake", "sleep", "infinity"] }

    function toggle() { Cfg.caffeine = !Cfg.caffeine }
}
