// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One half (up or down) of the antd InputNumber handler column
// (input-number/style/index.js): handleBg with a 1px colorBorder line on
// its inner edge (and on top of the down half), an UpOutlined / DownOutlined
// icon at fontSize / 2 in colorIcon, colorPrimary while hovered, colorFillAlter
// while pressed, colorTextDisabled at the bound. The column sits inside the
// border on the trailing side and slides in while the control is hovered or
// focused; the hovered half grows to 60%. Size and opacity changes animate
// over motionDurationMid like antd's `transition: all`.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

Item {
    id: root

    required property InputNumberStyle style
    property bool up: true
    property bool hovered
    property bool pressed
    // The other half is hovered (and enabled), so this half shrinks to 40%.
    property bool otherHovered
    // Top edge of the down half: the bottom of the up half.
    property real topEdge: 0

    readonly property AntToken token: style.token
    readonly property T.Control spin: style.spin
    readonly property real radius: Math.max(0, style.radius - token.lineWidth)

    z: 3
    x: spin.mirrored ? token.lineWidth : spin.width - width - token.lineWidth
    y: up ? token.lineWidth : topEdge
    width: style.handlesShown ? style.handleWidth : 0
    height: up ? (spin.height - 2 * token.lineWidth) * (hovered && enabled ? 0.6 : otherHovered ? 0.4 : 0.5)
               : spin.height - token.lineWidth - y
    opacity: style.handlesShown ? 1 : 0
    clip: true

    Behavior on width {
        NumberAnimation { duration: root.token.motionDurationMid; easing.type: Easing.Linear }
    }
    Behavior on height {
        NumberAnimation { duration: root.token.motionDurationMid; easing.type: Easing.Linear }
    }
    Behavior on opacity {
        NumberAnimation { duration: root.token.motionDurationMid; easing.type: Easing.Linear }
    }

    Rectangle {
        anchors.fill: parent
        color: root.pressed && root.enabled ? root.token.colorFillAlter : root.style.handleBg
        topRightRadius: root.up && !root.spin.mirrored ? root.radius : 0
        topLeftRadius: root.up && root.spin.mirrored ? root.radius : 0
        bottomRightRadius: !root.up && !root.spin.mirrored ? root.radius : 0
        bottomLeftRadius: !root.up && root.spin.mirrored ? root.radius : 0
    }

    // border-inline-start
    Rectangle {
        x: root.spin.mirrored ? root.width - width : 0
        width: root.token.lineWidth
        height: root.height
        color: root.token.colorBorder
    }
    // border-block-start of the down half
    Rectangle {
        visible: !root.up
        width: root.width
        height: root.token.lineWidth
        color: root.token.colorBorder
    }

    Icon {
        anchors.centerIn: parent
        name: root.up ? "UpOutlined" : "DownOutlined"
        size: Math.round(root.token.fontSize / 2)
        color: !root.enabled ? root.token.colorTextDisabled
             : root.hovered ? root.token.colorPrimary : root.token.colorIcon

        Behavior on color {
            ColorAnimation { duration: root.token.motionDurationMid; easing.type: Easing.Linear }
        }
    }
}
