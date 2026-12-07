// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The antd slider handle (slider/style/index.js): a colorBgElevated circle
// of handleSize (controlHeightLG / 4 = 10px) with a 2px colorPrimaryBorder
// ring. Hovered, pressed or focused it grows to controlHeightSM / 2 (12px)
// with a 2.5px colorPrimary ring and a 6px outline of colorPrimary at 20%.
// The item keeps the base size so Qt's slider maps the pointer correctly;
// the larger visuals overflow it.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property bool active          // hovered, pressed or focused
    property bool sliderHovered   // the pointer is over the slider

    readonly property real baseSize: token.controlHeightLG / 4
    readonly property real activeSize: token.controlHeightSM / 2
    readonly property real ringWidth: active && enabled ? token.lineWidth + 1.5 : token.lineWidth + 1
    readonly property real diameter: active && enabled ? activeSize : baseSize
    readonly property color ringColor: !enabled ? Qt.tint(token.colorBgContainer, token.colorTextDisabled)
                                     : active ? token.colorPrimary
                                     : sliderHovered ? token.colorPrimaryBorderHover : token.colorPrimaryBorder

    implicitWidth: baseSize
    implicitHeight: baseSize

    // 6px outline of the primary color at 20% while active.
    Rectangle {
        anchors.centerIn: parent
        width: root.diameter + 12
        height: width
        radius: width / 2
        color: Qt.rgba(root.token.colorPrimary.r, root.token.colorPrimary.g, root.token.colorPrimary.b, 0.2)
        opacity: root.active && root.enabled ? 1 : 0
        Behavior on width { NumberAnimation { duration: root.token.motionDurationMid } }
        Behavior on opacity { NumberAnimation { duration: root.token.motionDurationMid } }
    }
    // The box-shadow ring, then the circle.
    Rectangle {
        anchors.centerIn: parent
        width: root.diameter + 2 * root.ringWidth
        height: width
        radius: width / 2
        color: root.ringColor
        Behavior on width { NumberAnimation { duration: root.token.motionDurationMid } }
        Behavior on color { ColorAnimation { duration: root.token.motionDurationMid } }
    }
    Rectangle {
        anchors.centerIn: parent
        width: root.diameter
        height: width
        radius: width / 2
        color: root.token.colorBgElevated
        Behavior on width { NumberAnimation { duration: root.token.motionDurationMid } }
    }
}
