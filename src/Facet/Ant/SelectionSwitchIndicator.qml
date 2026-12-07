// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The antd switch track and handle (switch/style/index.js):
//   track  fontSize * lineHeight (22px) high, min width 44; small 16 x 28
//          colorTextQuaternary / colorTextTertiary (hover), colorPrimary /
//          colorPrimaryHover (hover) when checked
//   handle 18px (12 small) white circle 2px from the edge, shadow
//          0 2px 4px rgba(0,35,11,0.2), stretched by 30% while pressed
//   loading: LoadingOutlined spinning inside the handle
// Shared by Switch and SwitchDelegate.
import QtQuick
import QtQuick.Effects
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property bool checked
    property bool hovered
    property bool pressed
    property bool small
    property bool loading
    property bool focusVisible

    readonly property real trackPadding: 2
    readonly property real trackHeight: small ? token.controlHeight / 2 : token.fontSize * token.lineHeight
    readonly property real handleSize: trackHeight - trackPadding * 2
    readonly property real trackMinWidth: small ? handleSize * 2 + trackPadding * 2
                                                : handleSize * 2 + trackPadding * 4
    readonly property list<real> easeInOut: [0.42, 0, 0.58, 1, 1, 1]   // CSS ease-in-out

    // The switch waves with its text color (antd reads border-top-color,
    // which is currentColor on the borderless track).
    function wave() {
        waveEffect.trigger(root.token.colorText)
    }

    implicitWidth: trackMinWidth
    implicitHeight: trackHeight
    opacity: !enabled || loading ? token.opacityLoading : 1

    Wave {
        id: waveEffect
        radius: root.height / 2
        easing: root.token.motionEaseOutCirc
    }

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? (root.hovered && root.enabled && !root.loading ? root.token.colorPrimaryHover : root.token.colorPrimary)
                            : (root.hovered && root.enabled && !root.loading ? root.token.colorTextTertiary : root.token.colorTextQuaternary)

        Behavior on color { ColorAnimation { duration: root.token.motionDurationMid } }
    }

    Item {
        id: handle

        // While pressed the knob grows by 30% towards the middle of the track.
        readonly property real stretch: root.pressed && root.enabled && !root.loading ? root.handleSize * 0.3 : 0

        y: root.trackPadding
        x: root.checked ? root.width - root.handleSize - root.trackPadding - stretch : root.trackPadding
        width: root.handleSize + stretch
        height: root.handleSize

        Behavior on x { NumberAnimation { duration: root.token.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.easeInOut } }
        Behavior on width { NumberAnimation { duration: root.token.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.easeInOut } }

        RectangularShadow {
            anchors.fill: knob
            offset.y: 2
            blur: 4
            radius: knob.radius
            color: Qt.rgba(0, 35 / 255, 11 / 255, 0.2)
            visible: root.enabled
        }
        Rectangle {
            id: knob
            anchors.fill: parent
            radius: height / 2
            color: root.token.colorWhite
        }

        Icon {
            visible: root.loading
            anchors.centerIn: knob
            name: "LoadingOutlined"
            spin: true
            size: root.small ? Math.round(root.token.fontSizeIcon * 0.75) : root.token.fontSize
            color: root.checked ? root.token.colorPrimary : Qt.rgba(0, 0, 0, root.token.opacityLoading)
        }
    }

    FocusOutline {
        visible: root.focusVisible
        targetRadius: root.height / 2
        lineWidth: root.token.lineWidthFocus
        border.color: root.token.colorPrimaryBorder
    }
}
