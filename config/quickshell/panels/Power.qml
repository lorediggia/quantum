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
            model: [["󰌾", "hyprlock", "Lock"], ["󰤄", "systemctl suspend", "Suspend"], ["󰍃", "", "Log out", 1], ["󰜉", "systemctl reboot", "Restart", 1], ["󰐥", "systemctl poweroff", "Shut down", 1]]
            Btn {
                required property var modelData
                required property int index
                size: 52; iconSize: 18; active: pw.asking === index; icon: active ? "󰄬" : modelData[0]; tip: active ? "Click again to confirm" : modelData[2]
                onClicked: { if (modelData[3] && !active) return pw.asking = index; modelData[1] ? Util.spawn(modelData[1]) : Hypr.dispatch("exit()"); Ui.close() }
            }
        }
    }
}
