import QtQuick
import qs.core

Rectangle {
    id: t
    readonly property alias hovered: ma.containsMouse
    readonly property alias pressed: ma.pressed
    signal clicked()
    property string tip: ""
    signal rightClicked()
    onHoveredChanged: if (tip) Ui.hover(t, hovered)
    Component.onDestruction: Ui.hover(t, false)
    radius: 10; color: "transparent"
    Behavior on color { CAnim {} }
    MouseArea {
        id: ma
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: Ui.hover(t, false)
        onClicked: m => m.button === Qt.RightButton ? t.rightClicked() : t.clicked()
    }
}
