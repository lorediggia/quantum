import QtQuick

Btn {
    plain: true
    size: 30
    icon: "󰑐"
    onClicked: spin.restart()
    RotationAnimator on rotation { id: spin; running: false; from: 0; to: 360; duration: 700; easing.type: Easing.OutCubic }
}
