import QtQuick

WheelHandler {
    property real acc: 0
    signal step(int dir)
    target: null; acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onWheel: e => { acc += e.angleDelta.y || e.angleDelta.x; while (Math.abs(acc) >= 120) { const d = Math.sign(acc); acc -= d * 120; step(d) } }
}
