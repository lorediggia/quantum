import QtQuick
import QtQuick.Layouts
import qs.core
import qs.services
import qs.widgets

Panel {
    Head {
        icon: Notifs.icon; title: Cfg.dnd ? "do not disturb" : Notifs.count ? Notifs.count + " new" : "all clear"
        Btn { size: 30; icon: "󰂛"; active: Cfg.dnd; tip: "Do not disturb"; onClicked: Notifs.toggleDnd() }
        Btn { size: 30; icon: "󰩹"; visible: Notifs.count > 0; tip: "Clear all"; onClicked: Notifs.clear() }
    }
    ListView {
        Layout.fillWidth: true; implicitHeight: Math.min(count, 5) * 64; visible: count > 0; clip: true; model: Notifs.model
        delegate: NotifRow {
            id: row
            required property var modelData
            height: 64; iconSize: 30; color: hovered ? Theme.fgA(0.04) : "transparent"
            icon: Notifs.iconFor(modelData); summary: modelData.summary || modelData.appName; body: Notifs.plain(modelData.body)
            onClicked: Notifs.activate(modelData.id)
            onGone: modelData.dismiss()
            Btn { plain: true; size: 24; icon: "󰅖"; iconSize: 12; onClicked: row.modelData.dismiss() }
        }
    }
}
