pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    readonly property var icons: ({ launcher: "󰏗", audio: "󰕾", wifi: "󰖩", bluetooth: "󰂯", notifications: "󰂚", power: "󰐥", settings: "󰒓", wallpapers: "󰸉",
                                    overview: "󰖯", sidebar: "󱂬", caffeine: "󰛊", stickers: "󰞅", profile: "󰗑", gamemode: "󰊴", update: "󰚰", battery: "󰁹" })
    readonly property var names: ({ launcher: "Apps", audio: "Sound", wifi: "Wi-Fi", bluetooth: "Bluetooth", notifications: "Notifications", power: "Power", settings: "Settings",
                                    wallpapers: "Wallpapers", overview: "Windows", sidebar: "Dashboard", caffeine: "Keep awake", stickers: "Sticker", profile: "Power profile",
                                    gamemode: "Game mode", update: "Update", battery: "Battery" })
    property string open: ""
    property Item tip: null
    property Item pending: null
    property int tab: 0
    property string osd: ""
    property real osdValue: 0
    function toggle(name) { open = open === name ? "" : name }
    function hover(item, on) { if (on) { pending = item; delay.restart() } else if (pending === item || tip === item) { pending = tip = null; delay.stop() } }
    Timer { id: delay; interval: 450; onTriggered: root.tip = root.pending }
    function close() { open = "" }
    function show(kind, v) { osd = kind; osdValue = Math.max(0, Math.min(1, v)); hide.restart() }
    Timer { id: hide; interval: 1500; onTriggered: root.osd = "" }
}
