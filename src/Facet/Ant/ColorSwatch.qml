// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd's color block (color-picker/style/color-block.js): the color over a
// checkerboard of 2x2 tiles half its size, inside an `inset 0 0 1px
// colorTextQuaternary` edge and an `inset 0 0 0 1px colorFillSecondary`
// line. `cleared` draws antd's clear swatch instead: a 1px colorSplit frame
// crossed by the 2px red6 diagonal.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property color color: "transparent"
    property bool cleared
    // A hovered clear swatch frames itself in colorBorder.
    property bool hovered
    property real radius: token.borderRadiusSM

    implicitWidth: token.controlHeightSM
    implicitHeight: token.controlHeightSM

    ColorChecker {
        anchors.fill: parent
        visible: !root.cleared
        radius: root.radius
        cell: root.width / 4
        color: root.token.colorFillSecondary
    }
    Rectangle {
        anchors.fill: parent
        visible: !root.cleared
        radius: root.radius
        color: root.color
    }
    // inset 0 0 0 1px colorFillSecondary, over the color.
    Rectangle {
        anchors.fill: parent
        visible: !root.cleared
        radius: root.radius
        color: "transparent"
        border.width: root.token.lineWidth
        border.color: root.token.colorFillSecondary
    }
    // inset 0 0 1px colorTextQuaternary: a soft edge, about a third as strong.
    Rectangle {
        anchors.fill: parent
        visible: !root.cleared
        radius: root.radius
        color: "transparent"
        border.width: root.token.lineWidth
        border.color: Qt.rgba(root.token.colorTextQuaternary.r, root.token.colorTextQuaternary.g,
                              root.token.colorTextQuaternary.b, root.token.colorTextQuaternary.a * 0.35)
    }

    // Cleared: the frame and the red line from the top-right corner down-left.
    Item {
        anchors.fill: parent
        visible: root.cleared
        clip: true

        Rectangle {
            readonly property real lineWidth: root.token.lineWidth
            x: root.width + lineWidth - width
            y: -lineWidth
            width: 40
            height: 2
            color: root.token.red6
            antialiasing: true
            transform: Rotation { origin.x: 40 - root.token.lineWidth; origin.y: root.token.lineWidth; angle: -45 }
        }
    }
    Rectangle {
        anchors.fill: parent
        visible: root.cleared
        radius: root.radius
        color: "transparent"
        border.width: root.token.lineWidth
        border.color: root.hovered ? root.token.colorBorder : root.token.colorSplit

        Behavior on border.color {
            ColorAnimation { duration: root.token.motionDurationFast }
        }
    }
}
