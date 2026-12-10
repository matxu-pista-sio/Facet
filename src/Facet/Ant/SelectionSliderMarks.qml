// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd slider marks and dots (slider/style/index.js), drawn over the 12px
// strip of Slider and RangeSlider:
//   dots    8px circles (dotSize) with a 2px border on the rail, filled with
//           colorBgElevated; dotBorderColor (colorBorderSecondary) outside
//           the selected range, colorFillContentHover while the slider is
//           hovered, dotActiveBorderColor (colorPrimaryBorder) inside it;
//           disabled: trackBgDisabled (colorBgContainerDisabled)
//   labels  fontSize text centered under the dot (beside it when vertical,
//           marginFull = 5px after the strip), colorText inside the range,
//           colorTextDescription outside; a mark may set its own color
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    // [{ value, label, color, bold }] sorted by value.
    property var marks: []
    // Values that get a dot: the marks, plus every step with `dots`.
    property var dotValues: []
    property real from: 0
    property real to: 1
    // The selected range; marks and dots inside it are active.
    property real low: 0
    property real high: 0
    property bool included: true
    property bool horizontal: true
    property bool mirrored
    property bool sliderHovered
    // Distance from the strip's ends to the first and last positions.
    property real inset: 5

    readonly property real __span: to - from
    readonly property real __length: (horizontal ? width : height) - 2 * inset
    readonly property real __dotSize: 8
    readonly property real __dotBorder: token.lineWidth + 1
    readonly property real __labelGap: token.controlHeightLG / 8

    function fraction(v) {
        return root.__span === 0 ? 0 : (v - root.from) / root.__span
    }

    // Position of a value along the strip (x when horizontal, y when vertical).
    function position(v) {
        const f = root.fraction(v)
        if (root.horizontal)
            return root.inset + (root.mirrored ? 1 - f : f) * root.__length
        return root.inset + (1 - f) * root.__length
    }

    function active(v) {
        return root.included && v >= Math.min(root.low, root.high) - 1e-9 && v <= Math.max(root.low, root.high) + 1e-9
    }

    Repeater {
        model: root.dotValues

        delegate: Rectangle {
            id: dot
            required property real modelData
            readonly property bool on: root.active(modelData)

            x: root.horizontal ? root.position(modelData) - width / 2 : (root.width - width) / 2
            y: root.horizontal ? (root.height - height) / 2 : root.position(modelData) - height / 2
            width: root.__dotSize
            height: root.__dotSize
            radius: width / 2
            color: root.token.colorBgElevated
            border.width: root.__dotBorder
            border.color: !root.enabled ? root.token.colorBgContainerDisabled
                        : dot.on ? root.token.colorPrimaryBorder
                        : root.sliderHovered ? root.token.colorFillContentHover : root.token.colorBorderSecondary

            Behavior on border.color {
                ColorAnimation { duration: root.token.motionDurationSlow }
            }
        }
    }

    Repeater {
        model: root.marks

        delegate: Text {
            id: label
            required property var modelData

            x: root.horizontal ? root.position(modelData.value) - width / 2
                               : (root.mirrored ? -root.__labelGap - width : root.width + root.__labelGap)
            y: root.horizontal ? root.height : root.position(modelData.value) - height / 2
            height: Math.round(root.token.fontSize * root.token.lineHeight)
            verticalAlignment: Text.AlignVCenter
            text: modelData.label
            font.pixelSize: root.token.fontSize
            font.weight: modelData.bold ? root.token.fontWeightStrong : Font.Normal
            color: modelData.color !== undefined ? modelData.color
                 : root.active(modelData.value) ? root.token.colorText : root.token.colorTextDescription
        }
    }
}
