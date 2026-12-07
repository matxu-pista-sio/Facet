// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The antd radio circle (radio/style/index.js): radioSize = fontSizeLG
// (16px), 1px colorBorder, filled with colorPrimary when checked and a white
// dot of radioSize - 2 * (4 + lineWidth) (6px) that scales in over
// motionDurationSlow with motionEaseInOutCirc. Shared by RadioButton and
// RadioDelegate.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property bool checked
    property bool hovered
    property bool focusVisible

    readonly property real size: token.fontSizeLG
    readonly property real dotSize: size - (4 + token.lineWidth) * 2

    // Radios wave on every click (antd's "quick" wave for small controls).
    function wave() {
        waveEffect.trigger(circle.border.color.a > 0 ? circle.border.color : circle.color)
    }

    implicitWidth: size
    implicitHeight: size

    SelectionWave {
        id: waveEffect
        radius: root.size / 2
        spreadDuration: root.token.motionDurationSlow
        fadeDuration: root.token.motionDurationSlow
        easing: root.token.motionEaseInOut
    }

    Rectangle {
        id: circle
        anchors.fill: parent
        radius: width / 2
        border.width: root.token.lineWidth
        color: !root.enabled ? root.token.colorBgContainerDisabled
             : root.checked ? (root.hovered ? root.token.colorPrimaryHover : root.token.colorPrimary)
             : root.token.colorBgContainer
        border.color: !root.enabled ? root.token.colorBorder
                    : root.checked ? (root.hovered ? "transparent" : root.token.colorPrimary)
                    : root.hovered ? root.token.colorPrimary : root.token.colorBorder

        Behavior on color { ColorAnimation { duration: root.token.motionDurationMid } }
        Behavior on border.color { ColorAnimation { duration: root.token.motionDurationMid } }
    }

    Rectangle {
        id: dot

        property real progress: root.checked ? 1 : 0

        anchors.centerIn: parent
        width: root.dotSize
        height: root.dotSize
        radius: width / 2
        scale: progress
        opacity: progress
        visible: progress > 0
        color: root.enabled ? root.token.colorWhite : root.token.colorTextDisabled

        Behavior on progress {
            NumberAnimation {
                duration: root.token.motionDurationSlow
                easing.type: Easing.Bezier
                easing.bezierCurve: root.token.motionEaseInOutCirc
            }
        }
    }

    FocusOutline {
        visible: root.focusVisible
        targetRadius: root.size / 2
        lineWidth: root.token.lineWidthFocus
        border.color: root.token.colorPrimaryBorder
    }
}
