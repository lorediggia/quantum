import QtQuick
import qs.core
import qs.services
import qs.widgets

ListView {
    height: 66; interactive: false; model: Notifs.toasts
    add: Transition { Anim { property: "opacity"; from: 0; to: 1; duration: Theme.msIn } Anim { property: "height"; from: 0; duration: Theme.msIn } }
    remove: Transition { Anim { properties: "opacity,height"; to: 0; duration: Theme.msOut; easing.bezierCurve: Theme.curveOut } }
    displaced: Transition { Anim { property: "y" } }
    delegate: NotifRow {
        required property int index
        required property int nid
        required summary
        required body
        required icon
        height: 66; radius: 0; divider: index > 0
        onClicked: Notifs.activate(nid)
        onGone: Notifs.dismiss(nid)
    }
}
