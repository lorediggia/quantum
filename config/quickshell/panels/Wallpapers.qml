import QtQuick
import Qt.labs.folderlistmodel
import Quickshell.Io
import Quickshell.Widgets
import qs.core
import qs.widgets

Item {
    id: wp
    property string current: ""
    function apply(path) { current = path; Util.spawn(["wallpaper", path]); Ui.close() }
    implicitWidth: 3 * grid.cellWidth + 16; implicitHeight: 2 * grid.cellHeight + 16
    GridView {
        id: grid
        anchors { fill: parent; margins: 8 }
        clip: true; cellWidth: 236; cellHeight: 146; focus: true; keyNavigationWraps: true
        Component.onCompleted: forceActiveFocus()
        onCountChanged: currentIndex = Math.max(0, model.indexOf("file://" + wp.current))
        Keys.onReturnPressed: if (currentItem) wp.apply(currentItem.filePath)
        model: FolderListModel { folder: "file://" + Util.expand(Cfg.wallDir); nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]; caseSensitive: false; showDirs: false }
        delegate: Tile {
            id: cell
            required property string filePath
            required property url fileUrl
            required property int index
            width: grid.cellWidth; height: grid.cellHeight
            onClicked: wp.apply(filePath)
            onHoveredChanged: if (hovered) grid.currentIndex = index
            ClippingRectangle {
                anchors { fill: parent; margins: 8 }
                radius: 14; color: Theme.fgA(0.05); scale: cell.pressed ? 0.96 : cell.GridView.isCurrentItem ? 1.04 : 1
                Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                Image { anchors.fill: parent; source: cell.fileUrl; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(width, height) }
            }
        }
    }
    FileView { path: Cfg.home + "/.cache/wal/wallpaper"; watchChanges: true; onFileChanged: reload(); onLoaded: wp.current = text().trim() }
    Hint { anchors.centerIn: parent; text: grid.count ? "" : "󱇑  " + Cfg.wallDir }
}
