// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The hue or alpha slider of antd's color picker (color-picker/style/
// slider.js): an 8px rail with fully rounded ends and the inset edge, the
// hue spectrum or the color fading in over a 4px checkerboard, and a 12px
// handle whose outer line turns colorPrimaryActive while focused. Drag or
// use the arrow keys (Shift for bigger steps).
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    // false: the hue slider; true: the alpha slider.
    property bool alphaSlider
    // Position of the handle, 0..1.
    property real value: 0
    // Alpha: the color the rail fades in to (its alpha is ignored).
    property color color: "black"
    // The color inside the handle.
    property color handleColor: "transparent"
    property real stepSize: 0.01

    signal moved(real value)
    signal released()

    implicitWidth: 194
    implicitHeight: 8
    activeFocusOnTab: true

    Accessible.role: Accessible.Slider
    Accessible.name: alphaSlider ? qsTr("Alpha") : qsTr("Hue")

    function __moveTo(x: real) {
        root.moved(Math.max(0, Math.min(1, x / width)))
    }
    function __step(delta: real) {
        root.moved(Math.max(0, Math.min(1, value + delta)))
        root.released()
    }

    ColorChecker {
        anchors.fill: parent
        visible: root.alphaSlider
        radius: height / 2
        cell: 4
        color: root.token.colorFillSecondary
    }
    Rectangle {
        anchors.fill: parent
        visible: !root.alphaSlider
        radius: height / 2
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#ff0000" }
            GradientStop { position: 0.17; color: "#ffff00" }
            GradientStop { position: 0.33; color: "#00ff00" }
            GradientStop { position: 0.5; color: "#00ffff" }
            GradientStop { position: 0.67; color: "#0000ff" }
            GradientStop { position: 0.83; color: "#ff00ff" }
            GradientStop { position: 1; color: "#ff0000" }
        }
    }
    Rectangle {
        anchors.fill: parent
        visible: root.alphaSlider
        radius: height / 2
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.rgba(root.color.r, root.color.g, root.color.b, 0) }
            GradientStop { position: 1; color: Qt.rgba(root.color.r, root.color.g, root.color.b, 1) }
        }
    }
    // inset 0 0 1px colorTextQuaternary
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: "transparent"
        border.width: root.token.lineWidth
        border.color: Qt.rgba(root.token.colorTextQuaternary.r, root.token.colorTextQuaternary.g,
                              root.token.colorTextQuaternary.b, root.token.colorTextQuaternary.a * 0.35)
    }

    ColorHandle {
        token: root.token
        size: 12
        color: root.handleColor
        focused: root.activeFocus
        x: root.value * root.width - width / 2
        y: (root.height - height) / 2
    }

    MouseArea {
        anchors.fill: parent
        // antd's handle has a 16px hover target: give the 8px rail the same.
        anchors.topMargin: -4
        anchors.bottomMargin: -4
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => {
            root.forceActiveFocus(Qt.MouseFocusReason)
            root.__moveTo(mouse.x)
        }
        onPositionChanged: mouse => {
            if (pressed)
                root.__moveTo(mouse.x)
        }
        onReleased: root.released()
    }

    Keys.onPressed: event => {
        const big = (event.modifiers & Qt.ShiftModifier) ? 10 : 1
        if (event.key === Qt.Key_Left || event.key === Qt.Key_Down)
            root.__step(-root.stepSize * big)
        else if (event.key === Qt.Key_Right || event.key === Qt.Key_Up)
            root.__step(root.stepSize * big)
        else if (event.key === Qt.Key_Home)
            root.__step(-1)
        else if (event.key === Qt.Key_End)
            root.__step(1)
        else
            return
        event.accepted = true
    }
}
