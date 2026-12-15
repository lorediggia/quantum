import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.core
import qs.services
import qs.widgets

Panel {
    id: lc
    readonly property var apps: Apps.search(search.text)
    property bool keys: false
    function launch(i) { if (apps[i]) { Apps.launch(apps[i]); Ui.close() } }
    implicitWidth: 420; implicitHeight: 430; margin: 16; spacing: 12
    Keys.onPressed: e => {
        const step = { [Qt.Key_Down]: 1, [Qt.Key_Up]: -1, [Qt.Key_PageDown]: 7, [Qt.Key_PageUp]: -7, [Qt.Key_Tab]: 1, [Qt.Key_Backtab]: -1 }[e.key]
        if (!step) return
        keys = true; e.accepted = true
        list.currentIndex = Util.clamp(list.currentIndex + step, 0, list.count - 1)
    }
    HoverHandler { property point at; onPointChanged: { const p = point.scenePosition; if (p.x !== at.x || p.y !== at.y) { at = p; lc.keys = false } } }
    Field { id: search; Layout.fillWidth: true; implicitHeight: 40; hint: "󰍉"; Component.onCompleted: grab(); onTextChanged: list.currentIndex = 0; onAccepted: lc.launch(list.currentIndex) }
    ListView {
        id: list
        Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 4; reuseItems: true; highlightMoveDuration: 150; highlightMoveVelocity: -1
        model: ScriptModel { values: lc.apps }
        highlight: Rectangle { radius: 12; color: Theme.accA(0.13) }
        Hint { parent: list; anchors.centerIn: parent; text: list.count ? "" : "no matches" }
        delegate: Tile {
            id: row
            required property var modelData
            required property int index
            width: ListView.view.width; height: 46
            onHoveredChanged: if (hovered && !lc.keys) list.currentIndex = index
            onClicked: lc.launch(index)
            IconImage { id: icon; x: 12; anchors.verticalCenter: parent.verticalCenter; implicitSize: 24; source: Util.iconUrl(row.modelData.icon) }
            T {
                anchors { left: icon.right; leftMargin: 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                text: row.modelData.name; color: Theme.fgA(row.ListView.isCurrentItem ? 1 : 0.7); font.pixelSize: 13; elide: Text.ElideRight
            }
        }
    }
}
