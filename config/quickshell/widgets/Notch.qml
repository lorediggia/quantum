import QtQuick
import QtQuick.Shapes
import qs.core

Item {
    id: n
    property string edge: "top"
    property bool open: false
    property real bodyW: 0
    property real bodyH: 0
    property bool flush: false
    property real w: 0
    property real h: 0
    default property alias content: body.data
    readonly property alias p: reveal.p
    readonly property bool flat: edge === "top" || edge === "bottom"
    readonly property real r: Cfg.look.rad
    readonly property real along: (flat ? w : h) + (flush ? 1 : 2) * r
    readonly property real depth: (flat ? h : w) * p
    Binding on w { when: n.open && n.bodyW > 0; value: n.bodyW; restoreMode: Binding.RestoreNone }
    Binding on h { when: n.open && n.bodyH > 0; value: n.bodyH; restoreMode: Binding.RestoreNone }
    Behavior on w { enabled: n.p > 0; Anim {} }
    Behavior on h { enabled: n.p > 0; Anim {} }
    Reveal { id: reveal; open: n.open }
    width: flat ? along : depth; height: flat ? depth : along; visible: depth > 0

    Shape {
        id: s
        readonly property real d: n.depth
        readonly property real r: n.r
        readonly property bool deep: d >= 2 * r
        readonly property real fx: deep ? 0 : 2 * r - Math.sqrt(d * (4 * r - d))
        readonly property real tx: deep ? r : r + fx / 2
        readonly property real ty: deep ? r : d / 2
        readonly property real side: Math.max(ty, d - r)
        readonly property real farFx: n.flush ? 0 : fx
        readonly property real farTx: n.flush ? 0 : tx
        readonly property real end: n.along
        preferredRendererType: Shape.CurveRenderer
        transform: Matrix4x4 {
            matrix: n.edge === "top" ? Qt.matrix4x4() : n.edge === "bottom" ? Qt.matrix4x4(1, 0, 0, 0, 0, -1, 0, s.d, 0, 0, 1, 0, 0, 0, 0, 1)
                  : n.edge === "left" ? Qt.matrix4x4(0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) : Qt.matrix4x4(0, -1, 0, s.d, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
        }
        ShapePath {
            fillColor: Theme.bg; strokeColor: "transparent"; startX: s.fx; startY: -1
            PathLine { x: s.fx; y: 0 }
            PathArc { x: s.tx; y: s.ty; radiusX: s.r; radiusY: s.r }
            PathLine { x: s.tx; y: s.side }
            PathArc { x: 2 * s.r; y: s.d; radiusX: s.r; radiusY: s.r; direction: PathArc.Counterclockwise }
            PathLine { x: s.end - (n.flush ? 1 : 2) * s.r; y: s.d }
            PathArc { x: s.end - s.farTx; y: n.flush ? s.d + s.r : s.side; radiusX: s.r; radiusY: s.r; direction: n.flush ? PathArc.Clockwise : PathArc.Counterclockwise }
            PathLine { x: s.end - s.farTx; y: n.flush ? -1 : s.ty }
            PathArc { x: s.end - s.farFx; y: n.flush ? -1 : 0; radiusX: s.r; radiusY: s.r }
            PathLine { x: s.end - s.farFx; y: -1 }
        }
    }
    Item {
        clip: true; x: n.flat ? n.r : 0; y: n.flat ? 0 : n.r; width: n.flat ? n.w : n.depth; height: n.flat ? n.depth : n.h
        Item { id: body; x: n.edge === "left" ? parent.width - width : 0; y: n.edge === "top" ? parent.height - height : 0; width: n.w; height: n.h; opacity: reveal.alpha }
    }
}
