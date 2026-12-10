// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The saturation / brightness palette of antd's color picker (color-picker/
// style/picker.js): the pure hue under a white-to-transparent gradient
// (left to right) and a transparent-to-black one (top to bottom),
// borderRadiusSM corners, the inset edge, and the 16px handle clipped to the
// palette like antd's overflow: hidden. Pressing anywhere moves the handle.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property color hueColor: "red"
    property real saturation: 0
    property real brightness: 0
    property color handleColor: "transparent"

    signal moved(real saturation, real brightness)
    signal released()

    implicitWidth: 234
    implicitHeight: token.controlHeightLG * 4

    function __moveTo(x: real, y: real) {
        root.moved(Math.max(0, Math.min(1, x / width)), 1 - Math.max(0, Math.min(1, y / height)))
    }

    Rectangle {
        anchors.fill: parent
        radius: root.token.borderRadiusSM
        color: root.hueColor
    }
    Rectangle {
        anchors.fill: parent
        radius: root.token.borderRadiusSM
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#ffffffff" }
            GradientStop { position: 1; color: "#00ffffff" }
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: root.token.borderRadiusSM
        gradient: Gradient {
            GradientStop { position: 0; color: "#00000000" }
            GradientStop { position: 1; color: "#ff000000" }
        }
    }
    // inset 0 0 1px colorTextQuaternary
    Rectangle {
        anchors.fill: parent
        radius: root.token.borderRadiusSM
        color: "transparent"
        border.width: root.token.lineWidth
        border.color: Qt.rgba(root.token.colorTextQuaternary.r, root.token.colorTextQuaternary.g,
                              root.token.colorTextQuaternary.b, root.token.colorTextQuaternary.a * 0.35)
    }

    Item {
        anchors.fill: parent
        clip: true

        ColorHandle {
            token: root.token
            size: 16
            color: root.handleColor
            x: root.saturation * root.width - width / 2
            y: (1 - root.brightness) * root.height - height / 2
        }
    }

    MouseArea {
        anchors.fill: parent
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => root.__moveTo(mouse.x, mouse.y)
        onPositionChanged: mouse => {
            if (pressed)
                root.__moveTo(mouse.x, mouse.y)
        }
        onReleased: root.released()
    }
}
