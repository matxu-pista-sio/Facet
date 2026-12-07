// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Background of antd buttons: fill, 1px (or dashed) border, the 0 2px 0
// shadow, the click wave and the focus-visible outline. Shared by Button,
// ToolButton and RoundButton. Groups such as SpaceCompact square inner
// corners by setting the per-corner radii.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

Item {
    id: root

    required property T.AbstractButton button
    required property ButtonColors colors
    property real radius: 6
    property bool dashed
    property real topLeftRadius: radius
    property real topRightRadius: radius
    property real bottomLeftRadius: radius
    property real bottomRightRadius: radius

    readonly property AntToken __t: root.button.Ant.token

    Connections {
        target: root.button
        function onClicked() {
            if (root.button.Ant.wave && root.colors.waves)
                wave.trigger(root.colors.waveColor)
        }
    }

    Wave {
        id: wave
        radius: root.radius
        easing: root.__t.motionEaseOutCirc
    }

    // 0 2px 0 <shadow>
    Rectangle {
        visible: root.colors.shadow.a > 0
        width: parent.width
        height: parent.height
        y: root.__t.controlOutlineWidth
        topLeftRadius: root.topLeftRadius
        topRightRadius: root.topRightRadius
        bottomLeftRadius: root.bottomLeftRadius
        bottomRightRadius: root.bottomRightRadius
        color: root.colors.shadow
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: root.topLeftRadius
        topRightRadius: root.topRightRadius
        bottomLeftRadius: root.bottomLeftRadius
        bottomRightRadius: root.bottomRightRadius
        color: root.colors.background
        border.width: root.dashed ? 0 : root.__t.lineWidth
        border.color: root.colors.border

        Behavior on color {
            ColorAnimation { duration: root.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.__t.motionEaseInOut }
        }
        Behavior on border.color {
            ColorAnimation { duration: root.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.__t.motionEaseInOut }
        }
    }

    DashedBorder {
        visible: root.dashed
        color: root.colors.border
        lineWidth: root.__t.lineWidth
        topLeftRadius: root.topLeftRadius
        topRightRadius: root.topRightRadius
        bottomLeftRadius: root.bottomLeftRadius
        bottomRightRadius: root.bottomRightRadius
    }

    FocusOutline {
        visible: root.button.visualFocus
        targetRadius: root.radius
        lineWidth: root.__t.lineWidthFocus
        border.color: root.__t.colorPrimaryBorder
    }
}
