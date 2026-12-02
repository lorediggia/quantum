import QtQuick
import QtQuick.Window
import qs.core
import qs.services

Item {
    id: st
    required property int index
    required property string src
    required property real px
    required property real py
    required property int pz
    required property real rot
    required property real size
    required property bool fresh
    property point tilt
    property point vel
    property point last
    property real lastT: 0
    function save() { Stickers.set(index, { px: Math.round(x), py: Math.round(y) }) }
    function mark() { st.last = Qt.point(x, y); st.lastT = Date.now() }
    x: px; y: py; z: pz; rotation: rot; opacity: fresh ? 0 : 1
    width: face.implicitWidth / Screen.devicePixelRatio * size; height: face.implicitHeight / Screen.devicePixelRatio * size

    ParallelAnimation {
        id: land
        NumberAnimation { target: st; property: "opacity"; to: 1; duration: 260 }
        NumberAnimation { target: face; property: "scale"; from: 0.4; to: 1; duration: 520; easing.type: Easing.OutBack }
        onFinished: Stickers.set(st.index, { fresh: false })
    }
    SequentialAnimation {
        id: peel
        ParallelAnimation {
            NumberAnimation { target: face; property: "scale"; to: 0.6; duration: 160 }
            NumberAnimation { target: st; property: "opacity"; to: 0; duration: 160 }
        }
        ScriptAction { script: Stickers.drop(st.index) }
    }
    FrameAnimation {
        id: glide
        onTriggered: {
            const lo = Qt.point(30 - st.width, 30 - st.height), hi = Qt.point(st.parent.width - 30, st.parent.height - 30)
            let vx = st.vel.x * 0.93, vy = st.vel.y * 0.93
            st.x += vx; st.y += vy
            if (st.x < lo.x || st.x > hi.x) { st.x = Util.clamp(st.x, lo.x, hi.x); vx *= -0.45 }
            if (st.y < lo.y || st.y > hi.y) { st.y = Util.clamp(st.y, lo.y, hi.y); vy *= -0.45 }
            st.vel = Qt.point(vx, vy)
            if (Math.hypot(vx, vy) < 0.25) { stop(); st.save() }
        }
    }
    Image {
        id: face
        anchors.fill: parent; source: st.src; asynchronous: true; scale: ma.pressed ? 1.14 : ma.containsMouse ? 1.06 : 1
        Behavior on scale { enabled: !land.running && !peel.running; NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
        transform: [
            Rotation { origin { x: face.width / 2; y: face.height / 2 } axis { x: 1; y: 0; z: 0 } angle: st.tilt.y; Behavior on angle { NumberAnimation { duration: 180 } } },
            Rotation { origin { x: face.width / 2; y: face.height / 2 } axis { x: 0; y: 1; z: 0 } angle: st.tilt.x; Behavior on angle { NumberAnimation { duration: 180 } } }
        ]
        onStatusChanged: if (status === Image.Ready && st.fresh) land.start()
    }
    MouseArea {
        id: ma
        anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        drag { target: st; smoothed: false }
        onPositionChanged: m => {
            st.tilt = Qt.point((m.x / width - 0.5) * 40, (0.5 - m.y / height) * 40)
            if (!drag.active) return
            const k = 11.2 / Math.max(1, Date.now() - st.lastT)
            st.vel = Qt.point(st.vel.x * 0.3 + (st.x - st.last.x) * k, st.vel.y * 0.3 + (st.y - st.last.y) * k)
            st.mark()
        }
        onExited: st.tilt = Qt.point(0, 0)
        onPressed: m => {
            if (m.button === Qt.RightButton) return peel.start()
            glide.stop(); Stickers.raise(st.index); st.vel = Qt.point(0, 0); st.mark()
        }
        onReleased: {
            const speed = Math.hypot(st.vel.x, st.vel.y), cap = Math.min(1, 35 / speed)
            st.vel = Qt.point(st.vel.x * cap, st.vel.y * cap)
            speed > 0.6 ? glide.start() : st.save()
        }
        onWheel: w => Stickers.set(st.index, w.modifiers & Qt.ControlModifier ? { size: Util.clamp(st.size + Math.sign(w.angleDelta.y) * 0.1, 0.3, 3) } : { rot: st.rot + Math.sign(w.angleDelta.y) * 12 })
    }
}
