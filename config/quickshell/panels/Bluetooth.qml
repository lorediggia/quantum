import QtQuick
import qs.core
import qs.services
import qs.widgets

Panel {
    Head {
        icon: Bt.icon; title: !Bt.adapter ? "no adapter" : !Bt.on ? "off" : Bt.connected ? Bt.connected + " connected" : "on"
        Refresh { visible: Bt.on; onClicked: Bt.rescan() }
        Toggle { visible: !!Bt.adapter; checked: Bt.on; onClicked: Bt.setPower(!Bt.on) }
    }
    Hint { text: Bt.on && !Bt.devices.length ? "searching for devices…" : "" }
    Rows {
        values: Bt.on ? Bt.devices : []
        delegate: ListRow {
            id: row
            required property var modelData
            icon: Bt.glyph(modelData); title: modelData.name; active: modelData.connected; busy: Bt.busy(modelData)
            subtitle: modelData.connected ? (modelData.batteryAvailable ? Util.pct(modelData.battery) : "connected") : modelData.paired ? "paired" : ""
            onClicked: if (!busy) Bt.activate(modelData)
            onRightClicked: if (modelData.paired) modelData.forget()
            Connections { target: row.modelData; function onPairedChanged() { if (row.modelData.paired) row.modelData.connect() } }
        }
    }
}
