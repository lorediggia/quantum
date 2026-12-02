import QtQuick
import QtQuick.Layouts
import qs.core

Tile {
    id: r
    property string icon: ""
    property string summary: ""
    property string body: ""
    property real iconSize: 22
    property bool divider: false
    default property alias trailing: row.data
    signal gone()
    width: ListView.view.width; clip: true; opacity: 1 - Math.abs(x) / width
    Swipe { onGone: r.gone() }
    Rectangle { visible: r.divider; width: parent.width; height: 1; color: Theme.fgA(0.06) }
    RowLayout {
        id: row
        anchors { fill: parent; leftMargin: 14; rightMargin: 12; topMargin: 10; bottomMargin: 10 }
        spacing: 11
        Icon { Layout.alignment: Qt.AlignVCenter; size: r.iconSize; source: r.icon }
        ColumnLayout {
            spacing: 1
            T { Layout.fillWidth: true; text: r.summary; font { pixelSize: 11; weight: Font.Medium } elide: Text.ElideRight }
            T { Layout.fillWidth: true; visible: !!text; text: r.body; color: Theme.fgA(0.5); font.pixelSize: 10; maximumLineCount: 2; wrapMode: Text.WordWrap; elide: Text.ElideRight }
        }
    }
}
