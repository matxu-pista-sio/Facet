// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The antd checkbox box (checkbox/style/index.js): controlInteractiveSize
// (16px), 1px colorBorder, borderRadiusSM, colorPrimary when checked, an
// 8px colorPrimary square when indeterminate, and the white tick that grows
// in with motionEaseOutBack. Shared by CheckBox and CheckDelegate.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property int checkState: Qt.Unchecked
    property bool hovered
    property bool focusVisible

    readonly property bool checked: checkState === Qt.Checked
    readonly property bool indeterminate: checkState === Qt.PartiallyChecked
    readonly property real size: token.controlInteractiveSize

    // The checkbox only waves when it becomes checked, like antd. The wave
    // takes the box's border color, or its fill when the border is hidden.
    function wave() {
        if (checked)
            waveEffect.trigger(box.border.color.a > 0 ? box.border.color : box.color)
    }

    implicitWidth: size
    implicitHeight: size

    SelectionWave {
        id: waveEffect
        radius: root.token.borderRadiusSM
        spreadDuration: root.token.motionDurationSlow
        fadeDuration: root.token.motionDurationSlow
        easing: root.token.motionEaseInOut
    }

    Rectangle {
        id: box
        anchors.fill: parent
        radius: root.token.borderRadiusSM
        border.width: root.token.lineWidth
        color: !root.enabled ? root.token.colorBgContainerDisabled
             : root.checked ? (root.hovered ? root.token.colorPrimaryHover : root.token.colorPrimary)
             : root.token.colorBgContainer
        border.color: !root.enabled ? root.token.colorBorder
                    : root.checked ? (root.hovered ? "transparent" : root.token.colorPrimary)
                    : root.hovered ? root.token.colorPrimary : root.token.colorBorder

        Behavior on color { ColorAnimation { duration: root.token.motionDurationSlow } }
        Behavior on border.color { ColorAnimation { duration: root.token.motionDurationSlow } }

        // Indeterminate: a centered square of fontSizeLG / 2.
        Rectangle {
            visible: root.indeterminate
            anchors.centerIn: parent
            width: root.token.fontSizeLG / 2
            height: width
            color: root.enabled ? root.token.colorPrimary : root.token.colorTextDisabled
        }
    }

    // The tick: the bottom-right L of a (size/14*5) x (size/14*8) box with
    // lineWidthBold borders. CSS places it at (size/4 - lineWidth,
    // size/2 - lineWidth) inside the 1px border and applies
    // `rotate(45deg) scale(s) translate(-50%,-50%)` about its own center;
    // the transform list below is the same chain, applied in that order.
    Item {
        id: tick

        property real progress: root.checked ? 1 : 0
        readonly property real w: root.size / 14 * 5
        readonly property real h: root.size / 14 * 8
        readonly property color stroke: root.enabled ? root.token.colorWhite : root.token.colorTextDisabled

        x: root.size / 4
        y: root.size / 2
        width: w
        height: h
        visible: !root.indeterminate && progress > 0

        transform: [
            Translate { x: -tick.w / 2; y: -tick.h / 2 },
            Scale { origin.x: tick.w / 2; origin.y: tick.h / 2; xScale: tick.progress; yScale: tick.progress },
            Rotation { origin.x: tick.w / 2; origin.y: tick.h / 2; angle: 45 }
        ]

        Rectangle {
            x: tick.w - root.token.lineWidthBold
            width: root.token.lineWidthBold
            height: tick.h
            color: tick.stroke
            antialiasing: true
        }
        Rectangle {
            y: tick.h - root.token.lineWidthBold
            width: tick.w
            height: root.token.lineWidthBold
            color: tick.stroke
            antialiasing: true
        }

        Behavior on progress {
            SequentialAnimation {
                // Checking waits motionDurationFast, then grows with
                // motionEaseOutBack; unchecking shrinks with motionEaseInBack.
                PauseAnimation { duration: root.checked ? root.token.motionDurationFast : 0 }
                NumberAnimation {
                    duration: root.checked ? root.token.motionDurationMid : root.token.motionDurationFast
                    easing.type: Easing.Bezier
                    easing.bezierCurve: root.checked ? root.token.motionEaseOutBack : root.token.motionEaseInBack
                }
            }
        }
    }

    FocusOutline {
        visible: root.focusVisible
        targetRadius: root.token.borderRadiusSM
        lineWidth: root.token.lineWidthFocus
        border.color: root.token.colorPrimaryBorder
    }
}
