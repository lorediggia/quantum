import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services
import qs.widgets

Item {
    id: st
    readonly property var look: Cfg.look
    readonly property var bar: Cfg.bar
    property bool resetting: false
    component Opt: RowLayout {
        property alias label: text.text
        Layout.fillWidth: true; Layout.preferredHeight: 28; spacing: 12
        T { id: text; Layout.fillWidth: true; color: Theme.fgA(0.75); font.pixelSize: 12 }
    }
    component Switch: Opt { id: sw; property alias checked: toggle.checked; signal flipped(); Toggle { id: toggle; onClicked: sw.flipped() } }
    component Page: ColumnLayout { property int n; visible: Ui.tab === n; Layout.fillWidth: true; spacing: 10 }
    component Meter: ColumnLayout {
        property alias label: name.text
        property alias value: val.text
        property alias a: graph.a
        property alias b: graph.b
        property alias max: graph.max
        Layout.fillWidth: true; spacing: 6
        RowLayout { Caption { id: name; Layout.fillWidth: true } T { id: val; color: Theme.fgA(0.6); font { pixelSize: 11; weight: Font.Medium } } }
        Graph { id: graph; Layout.fillWidth: true; implicitHeight: 52; span: Sys.span }
    }

    ColumnLayout {
        anchors { fill: parent; margins: 24 }
        spacing: 20
        RowLayout {
            spacing: 6
            Repeater {
                model: [["󰏘", "Appearance"], ["󱔓", "Bar"], ["󰍹", "Desktop"], ["󰋹", "Library"], ["󰓅", "System"]]
                Btn { required property var modelData; required property int index; size: 34; icon: modelData[0]; tip: modelData[1]; plain: !active; active: Ui.tab === index; onClicked: Ui.tab = index }
            }
            Item { Layout.fillWidth: true }
            Btn { size: 34; plain: !active; icon: active ? "󰄬" : "󰦛"; active: st.resetting; tip: active ? "Click again to reset everything" : "Reset settings"; onClicked: st.resetting ? Cfg.reset() : st.resetting = true }
            Timer { interval: 3000; running: st.resetting; onTriggered: st.resetting = false }
        }
        Flickable {
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true; contentHeight: page.implicitHeight
            ColumnLayout {
                id: page
                width: parent.width
                Page {
                    n: 0
                    Opt { label: "Theme"; Chips { options: [{ value: false, label: "󰖔" }, { value: true, label: "󰖨" }]; current: st.look.light; onPicked: v => st.look.light = v } }
                    Row {
                        id: swatches
                        readonly property real s: Math.floor((width - 7 * spacing) / 8)
                        Layout.fillWidth: true; spacing: 8
                        Repeater {
                            model: ["", ...Theme.swatches.slice(0, 7)]
                            Tile {
                                required property string modelData
                                width: swatches.s; height: swatches.s; radius: Math.round(swatches.s * 0.36); color: modelData || Theme.fgA(0.08)
                                border { width: st.look.accent === modelData ? 2 : 0; color: Theme.fg }
                                onClicked: st.look.accent = modelData
                                T { anchors.centerIn: parent; visible: !parent.modelData; text: "󰸉"; color: Theme.fgA(0.6); font.pixelSize: 12 }
                            }
                        }
                    }
                    Repeater {
                        model: [["Corner radius", "rad", 0, 30, 1], ["Bar height", "barH", 28, 60, 1], ["Frame thickness", "edge", 0, 30, 1], ["Drawer width", "drawerW", 260, 460, 20], ["Animation speed", "speed", 0.5, 2, 0.1, "×"]]
                        Opt {
                            required property var modelData
                            label: modelData[0]
                            Stepper { value: st.look[modelData[1]]; from: modelData[2]; to: modelData[3]; step: modelData[4]; suffix: modelData[5] ?? ""; onMoved: v => st.look[modelData[1]] = v }
                        }
                    }
                }
                Page {
                    n: 1
                    Item {
                        id: order
                        property int from: -1
                        property int to: -1
                        readonly property var on: st.bar.buttons
                        readonly property real step: Math.min(34, width / Math.max(1, on.length))
                        function slot(i) { return from < 0 || i === from ? i : i > from && i <= to ? i - 1 : i < from && i >= to ? i + 1 : i }
                        Layout.fillWidth: true; implicitHeight: 28
                        Repeater {
                            model: order.on
                            Btn {
                                required property string modelData
                                required property int index
                                x: order.slot(index) * order.step; z: dh.active ? 1 : 0; plain: true; size: 28; icon: Act.icon(modelData); lit: true
                                Behavior on x { enabled: !dh.active; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                                onXChanged: if (dh.active) order.to = Util.clamp(Math.round(x / order.step), 0, order.on.length - 1)
                                onClicked: st.bar.buttons = order.on.filter(k => k !== modelData)
                                DragHandler {
                                    id: dh
                                    yAxis.enabled: false; xAxis { minimum: 0; maximum: (order.on.length - 1) * order.step }
                                    onActiveChanged: {
                                        if (active) return order.from = order.to = parent.index
                                        const a = order.on.slice()
                                        a.splice(order.to, 0, a.splice(order.from, 1)[0])
                                        order.from = -1
                                        st.bar.buttons = a
                                    }
                                }
                            }
                        }
                    }
                    Flow {
                        Layout.fillWidth: true; spacing: 6
                        Repeater {
                            model: Object.keys(Ui.icons).filter(k => !st.bar.buttons.includes(k))
                            Btn { required property string modelData; plain: true; size: 28; icon: Act.icon(modelData); opacity: hovered ? 1 : 0.35; onClicked: st.bar.buttons = [...st.bar.buttons, modelData] }
                        }
                    }
                    Opt { label: "Workspaces"; Stepper { value: st.bar.wsCount; to: 10; onMoved: v => st.bar.wsCount = v } }
                    Repeater {
                        model: [["japanese", "Japanese numerals"], ["appName", "Focused app"], ["clock24", "24-hour clock"], ["seconds", "Seconds"], ["date", "Date"], ["media", "Now playing"]]
                        Switch { required property var modelData; label: modelData[1]; checked: st.bar[modelData[0]]; onFlipped: st.bar[modelData[0]] = !checked }
                    }
                }
                Page {
                    n: 2
                    Switch { label: "Icons"; checked: Cfg.desktop.show; onFlipped: Cfg.desktop.show = !checked }
                    Opt { label: "Icon size"; Stepper { value: Cfg.desktop.size; from: 32; to: 96; step: 8; onMoved: v => Cfg.desktop.size = v } }
                }
                Page {
                    n: 3
                    Caption { text: "Stickers" }
                    Chips { Layout.fillWidth: true; options: [{ value: "", label: "All" }, ...Stickers.packs]; current: Cfg.pack; onPicked: v => Cfg.pack = v }
                    Caption { text: "Wallpapers"; Layout.topMargin: 10 }
                    Field { Layout.fillWidth: true; implicitHeight: 28; hint: "󰉋"; text: Cfg.wallDir; onAccepted: Cfg.wallDir = text }
                }
                Page {
                    n: 4
                    spacing: 16
                    Meter { label: "CPU"; value: Util.pct(Sys.cur("cpu")); a: Sys.h.cpu ?? [] }
                    Meter { label: "Memory"; value: Sys.bytes(Sys.cur("mem") * Sys.memTotal) + " / " + Sys.bytes(Sys.memTotal); a: Sys.h.mem ?? [] }
                    Meter { visible: !!Sys.gpu; label: "GPU"; value: Sys.gpu ? `${Sys.gpu[0]}%  ·  ${Sys.bytes(Sys.gpu[1] * 1048576)}  ·  ${Math.round(Sys.gpu[3])}°` : ""; a: Sys.h.gpu ?? [] }
                    Meter { label: "Network"; value: `↓ ${Sys.bytes(Sys.cur("rx"))}/s  ↑ ${Sys.bytes(Sys.cur("tx"))}/s`; a: Sys.h.rx ?? []; b: Sys.h.tx ?? []; max: Sys.peak("rx", "tx") }
                    Meter { label: "Disk"; value: `R ${Sys.bytes(Sys.cur("rd"))}/s  W ${Sys.bytes(Sys.cur("wr"))}/s`; a: Sys.h.rd ?? []; b: Sys.h.wr ?? []; max: Sys.peak("rd", "wr") }
                }
            }
        }
    }
}
