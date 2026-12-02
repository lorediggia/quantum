pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.core

Singleton {
    id: root
    readonly property bool active: Cfg.caffeine && !(Power.hasBattery && !Power.charging && Power.percent <= 10)
    readonly property string icon: active ? "󰅶" : "󰛊"
    function toggle() { Cfg.caffeine = !Cfg.caffeine }
    Process { running: root.active; command: ["systemd-inhibit", "--what=idle", "--who=caffeine", "--why=keep awake", "sleep", "infinity"] }
}
