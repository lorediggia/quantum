import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.core
import qs.services
import qs.widgets

Item {
    id: bar
    readonly property var opt: Cfg.bar
    readonly property real pill: Math.min(26, height - 8)
    readonly property var used: Hyprland.workspaces.values.map(w => w.id)
    function pillX(name) { const p = Array.from(pills.children).find(p => p.modelData === name); return p ? p.mapToItem(null, p.width / 2, 0).x : -1 }

    Row {
        anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
        spacing: 18
        Row {
            visible: bar.opt.wsCount > 0; spacing: 8
            Wheel { onStep: d => Hypr.dispatch(`focus({ workspace = "e${d > 0 ? "+" : "-"}1" })`) }
            Repeater {
                model: bar.opt.wsCount
                Tile {
                    id: ws
                    required property int index
                    readonly property bool focused: Hyprland.focusedWorkspace?.id === index + 1
                    width: bar.pill; height: bar.pill; opacity: bar.used.includes(index + 1) ? 1 : 0.3
                    Behavior on opacity { NumberAnimation { duration: 240 } }
                    onClicked: Hypr.workspace(index + 1)
                    T {
                        anchors.centerIn: parent; text: Hypr.label(ws.index + 1); scale: ws.pressed ? 0.85 : ws.focused ? 1.1 : 1
                        color: ws.focused ? Theme.fg : ws.hovered ? Theme.accent : Theme.fgA(0.6)
                        font { family: bar.opt.japanese ? Theme.jp : Theme.mono; pixelSize: 15; weight: ws.focused ? Font.Bold : Font.Medium }
                        Behavior on color { CAnim {} }
                        Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutBack } }
                    }
                }
            }
        }
        T {
            readonly property string app: ToplevelManager.activeToplevel?.appId ?? ""
            anchors.verticalCenter: parent.verticalCenter; visible: bar.opt.appName
            text: app ? Apps.name(app) : "󰋜"; color: app ? Theme.fgA(0.55) : Theme.accent
            font { pixelSize: app ? 12 : 16; weight: Font.Medium; letterSpacing: 0.4 }
        }
    }
    Row {
        id: center
        anchors.centerIn: parent; spacing: 12
        TapHandler { onTapped: Ui.toggle("sidebar") }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        SystemClock { id: clock; precision: bar.opt.seconds ? SystemClock.Seconds : SystemClock.Minutes }
        T { id: time; text: Qt.formatTime(clock.date, (bar.opt.clock24 ? "hh:mm" : "h:mm AP") + (bar.opt.seconds ? ":ss" : "")); font { pixelSize: 17; weight: Font.Medium; letterSpacing: 1 } }
        T { visible: bar.opt.date; anchors.baseline: time.baseline; text: Qt.formatDate(clock.date, "ddd d MMM").toUpperCase(); color: Theme.fgA(0.45); font { pixelSize: 11; weight: Font.Medium; letterSpacing: 0.8 } }
    }
    Track {
        anchors { right: pills.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
        height: bar.pill; room: Math.min(320, pills.x - 10 - (bar.width + center.width) / 2 - 24)
    }
    Row {
        id: pills
        anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
        spacing: 6
        Repeater {
            model: bar.opt.buttons.filter(b => b !== "battery" || Power.hasBattery)
            Btn {
                id: pill
                required property string modelData
                plain: true; size: bar.pill; icon: Act.icon(modelData); label: modelData === "battery" ? Power.pct : ""
                active: Ui.open === modelData; lit: modelData === "caffeine" && Caffeine.active; tip: Ui.names[modelData] ?? ""; dot: Act.dot(modelData)
                onClicked: Act.run(modelData)
                onRightClicked: Act.alt(modelData)
                Wheel { enabled: pill.modelData === "audio"; onStep: d => Audio.step(d) }
            }
        }
    }
}
