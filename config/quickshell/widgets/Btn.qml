import QtQuick
import qs.core

Tile {
    id: b
    property string icon: ""
    property string label: ""
    property bool active: false
    property bool lit: false
    property bool plain: false
    property bool dot: false
    property real size: 26
    property real iconSize: 15
    readonly property color ink: active ? Theme.fg : hovered || lit ? Theme.accent : Theme.fgA(0.6)
    implicitWidth: label ? row.implicitWidth + 16 : size; implicitHeight: size; radius: size * 0.36; opacity: enabled ? 1 : 0.35
    color: plain ? "transparent" : active ? Theme.accA(0.22) : hovered ? Theme.accA(0.12) : Theme.fgA(0.05)
    Row {
        id: row
        anchors.centerIn: parent; spacing: 6; scale: b.pressed ? 0.85 : 1
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
        T { anchors.verticalCenter: parent.verticalCenter; visible: !!text; text: b.icon; color: b.ink; font.pixelSize: b.iconSize; Behavior on color { CAnim {} } }
        T { anchors.verticalCenter: parent.verticalCenter; visible: !!text; text: b.label; color: b.ink; font { pixelSize: 11; weight: Font.Medium } Behavior on color { CAnim {} } }
    }
    Rectangle {
        visible: b.dot
        x: b.width - width - y; y: Math.max(4, b.size * 0.12)
        width: 5; height: 5; radius: 2.5; color: Theme.accent
    }
}
