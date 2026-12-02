import QtQuick
import QtQuick.Layouts
import Quickshell

ListView {
    property alias values: m.values
    property real row: 48
    Layout.fillWidth: true; Layout.leftMargin: -8; Layout.rightMargin: -8
    implicitHeight: Math.min(count, 5) * row; visible: count > 0; clip: true; spacing: 2
    model: ScriptModel { id: m }
}
