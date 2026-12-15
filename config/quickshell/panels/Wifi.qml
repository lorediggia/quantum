import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import qs.services
import qs.widgets

Panel {
    id: wf
    property var asking: null
    property string error: ""
    function join(n) { error = ""; Net.secured(n) && !n.known ? ask(n) : n.connect() }
    function ask(n) { asking = n; pass.text = ""; pass.grab() }
    function submit() { asking.connectWithPsk(pass.text); asking = null }
    Head {
        icon: Net.icon; title: !Net.on ? "off" : Net.active?.name ?? "disconnected"
        Refresh { visible: Net.on; onClicked: Net.rescan() }
        Toggle { checked: Net.on; onClicked: Net.toggle() }
    }
    RowLayout {
        visible: !!wf.asking; spacing: 8
        Field { id: pass; Layout.fillWidth: true; secret: true; hint: "󰌾"; onAccepted: wf.submit() }
        Btn { size: 36; icon: "󰁔"; active: true; enabled: !!pass.text; onClicked: wf.submit() }
    }
    Hint { error: true; text: wf.error }
    Hint { text: Net.on && !Net.nets.length ? "searching for networks…" : "" }
    Rows {
        values: Net.nets
        delegate: ListRow {
            id: row
            required property var modelData
            icon: Net.bars(modelData); title: modelData.name; active: modelData.connected; busy: modelData.stateChanging
            subtitle: modelData.connected ? "connected" : modelData.known ? "saved" : ""
            onClicked: modelData.connected ? modelData.disconnect() : wf.join(modelData)
            onRightClicked: if (modelData.known) modelData.forget()
            Connections {
                target: row.modelData
                function onConnectionFailed(reason) { reason === ConnectionFailReason.NoSecrets ? wf.ask(row.modelData) : wf.error = "couldn't connect" }
            }
        }
    }
}
