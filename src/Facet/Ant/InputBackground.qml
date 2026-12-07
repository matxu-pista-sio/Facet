// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Background of antd inputs and selects: fill, 1px border (or the bottom line
// of the underlined variant), the 0 0 0 2px focus shadow of outlined inputs
// and the 1px inner outline of focused borderless inputs. Colors come from
// an InputColors. Groups (Input addons, SpaceCompact) square inner corners
// through the per-corner radii, like ButtonBackground.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property InputColors colors
    // `transition: all` duration: motionDurationMid for inputs, Slow for
    // Select and TextArea.
    property int duration: colors.token.motionDurationMid
    property real radius: 6
    property real topLeftRadius: radius
    property real topRightRadius: radius
    property real bottomLeftRadius: radius
    property real bottomRightRadius: radius

    readonly property AntToken __t: colors.token
    readonly property real __outline: __t.controlOutlineWidth

    // 0 0 0 2px <controlOutline>: a ring around the border while focused.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -root.__outline
        visible: color.a > 0 || border.color.a > 0
        topLeftRadius: root.topLeftRadius > 0 ? root.topLeftRadius + root.__outline : 0
        topRightRadius: root.topRightRadius > 0 ? root.topRightRadius + root.__outline : 0
        bottomLeftRadius: root.bottomLeftRadius > 0 ? root.bottomLeftRadius + root.__outline : 0
        bottomRightRadius: root.bottomRightRadius > 0 ? root.bottomRightRadius + root.__outline : 0
        color: "transparent"
        border.width: root.__outline
        border.color: root.colors.shadow

        Behavior on border.color {
            ColorAnimation { duration: root.duration; easing.type: Easing.Bezier; easing.bezierCurve: root.colors.easeCurve }
        }
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: root.colors.underlined ? 0 : root.topLeftRadius
        topRightRadius: root.colors.underlined ? 0 : root.topRightRadius
        bottomLeftRadius: root.colors.underlined ? 0 : root.bottomLeftRadius
        bottomRightRadius: root.colors.underlined ? 0 : root.bottomRightRadius
        color: root.colors.background
        border.width: root.colors.outlined || root.colors.filled ? root.__t.lineWidth : 0
        border.color: root.colors.border

        Behavior on color {
            ColorAnimation { duration: root.duration; easing.type: Easing.Bezier; easing.bezierCurve: root.colors.easeCurve }
        }
        Behavior on border.color {
            ColorAnimation { duration: root.duration; easing.type: Easing.Bezier; easing.bezierCurve: root.colors.easeCurve }
        }
    }

    // Underlined: only the bottom border is drawn.
    Rectangle {
        visible: root.colors.underlined
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: root.__t.lineWidth
        color: root.colors.border

        Behavior on color {
            ColorAnimation { duration: root.duration; easing.type: Easing.Bezier; easing.bezierCurve: root.colors.easeCurve }
        }
    }

    // Borderless: outline 1px with offset -1px, i.e. a 1px ring at the edge.
    Rectangle {
        visible: root.colors.focusOutline.a > 0
        anchors.fill: parent
        topLeftRadius: root.topLeftRadius
        topRightRadius: root.topRightRadius
        bottomLeftRadius: root.bottomLeftRadius
        bottomRightRadius: root.bottomRightRadius
        color: "transparent"
        border.width: root.__t.lineWidth
        border.color: root.colors.focusOutline
    }
}
