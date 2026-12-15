pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.core

Singleton {
    id: root
    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter?.enabled ?? false
    readonly property string icon: on ? "󰂯" : "󰂲"
    readonly property var devices: [...(adapter?.devices.values ?? [])].filter(d => d.name && !/^([0-9a-f]{2}[-:]){5}[0-9a-f]{2}$/i.test(d.name)).sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))
    readonly property int connected: devices.filter(d => d.connected).length
    Binding { target: root.adapter; property: "discovering"; value: Ui.open === "bluetooth"; when: root.on }
    function setPower(enable) { if (enable) Util.spawn(["rfkill", "unblock", "bluetooth"]); if (adapter) adapter.enabled = enable }
    function rescan() { Util.spawn(["bluetoothctl", "--timeout", "10", "scan", "on"]) }
    function busy(d) { return d.pairing || d.state === BluetoothDeviceState.Connecting || d.state === BluetoothDeviceState.Disconnecting }
    function activate(d) { d.connected ? d.disconnect() : d.paired ? d.connect() : (d.trusted = true, d.pair()) }
    function glyph(d) { return [[/head|audio/, "󰋋"], [/keyboard/, "󰌌"], [/mouse/, "󰍽"], [/phone/, "󰏲"], [/computer/, "󰍹"], [/gaming/, "󰊴"]].find(g => g[0].test(d.icon))?.[1] ?? "󰂯" }
}
