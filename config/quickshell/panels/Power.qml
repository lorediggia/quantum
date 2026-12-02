import QtQuick
import qs.core
import qs.services
import qs.widgets

Panel {
    id: pw
    property int asking: -1
    Timer { interval: 3000; running: pw.asking >= 0; onTriggered: pw.asking = -1 }
    Row {
        spacing: 10
        Repeater {
            model: [["󰌾", "lock"], ["󰤄", "suspend"], ["󰍃", "logout", 1], ["󰜉", "reboot", 1], ["󰐥", "poweroff", 1]]
            Btn {
                required property var modelData
                required property int index
                size: 52; iconSize: 18; active: pw.asking === index; icon: active ? "󰄬" : modelData[0]
                onClicked: { if (modelData[2] && !active) return pw.asking = index; Power[modelData[1]](); Ui.close() }
            }
        }
    }
}
