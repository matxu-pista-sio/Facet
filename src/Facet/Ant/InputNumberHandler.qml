// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One half (up or down) of the antd InputNumber handler column
// (input-number/style/index.js): handleBg with a 1px colorBorder line on
// its inner edge (and on top of the down half), an UpOutlined / DownOutlined
// icon at fontSize / 2 in colorIcon, colorPrimary while hovered, colorFillAlter
// while pressed, colorTextDisabled at the bound. Size and opacity changes
// animate over motionDurationMid like antd's `transition: all`.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property bool up: true
    property bool hovered
    property bool pressed
    property color background: token.colorBgContainer
    property real radius: 0
    property bool mirrored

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
        color: root.pressed && root.enabled ? root.token.colorFillAlter : root.background
        topRightRadius: root.up && !root.mirrored ? root.radius : 0
        topLeftRadius: root.up && root.mirrored ? root.radius : 0
        bottomRightRadius: !root.up && !root.mirrored ? root.radius : 0
        bottomLeftRadius: !root.up && root.mirrored ? root.radius : 0
    }

    // border-inline-start
    Rectangle {
        x: root.mirrored ? root.width - width : 0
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
