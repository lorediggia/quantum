import QtQuick
import QtQuick.Shapes
import qs.core

Rectangle {
    id: g
    property var a: []
    property var b: []
    property real max: 1
    property int span: 60
    function pts(v, area) {
        const p = v.map((y, i) => Qt.point((span - v.length + i) * width / (span - 1), height * (1 - Math.min(1, y / max))))
        return area && p.length ? [Qt.point(p[0].x, height), ...p, Qt.point(width, height)] : p
    }
    radius: 10
    color: Theme.fgA(0.04)
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: "transparent"; fillColor: Theme.accA(0.16); PathPolyline { path: g.pts(g.a, true) } }
        ShapePath { strokeColor: Theme.accent; strokeWidth: 1.5; fillColor: "transparent"; PathPolyline { path: g.pts(g.a) } }
        ShapePath { strokeColor: Theme.fgA(0.4); strokeWidth: 1.2; fillColor: "transparent"; PathPolyline { path: g.pts(g.b) } }
    }
}
