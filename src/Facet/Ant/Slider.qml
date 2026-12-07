// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Slider.
//
//     Slider { from: 0; to: 100; value: 30; stepSize: 1 }
//     Slider { orientation: Qt.Vertical; height: 200 }
//
// A 4px colorFillTertiary rail with a colorPrimaryBorder track, the 10px
// handle with its 2px ring that grows while hovered, pressed or focused,
// and antd's value tooltip above the handle while hovered or dragged.
// Sizes and colors follow antd's slider/style/index.js.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Slider {
    id: control

    // antd's `tooltip` prop: `tooltipVisible: false` never shows the value
    // tooltip, `tooltipOpen: true` always shows it (antd tooltip.open). Facet
    // additions; `import Facet.Ant` makes them known to qmllint.
    property bool tooltipVisible: true
    property bool tooltipOpen: false

    readonly property AntToken __t: Ant.token
    readonly property real __railSize: 4
    readonly property real __strip: __railSize * 3
    // antd's margin around the 12px strip: (controlHeight - handleSize) / 2.
    readonly property real __margin: (__t.controlHeight - __t.controlHeightLG / 4) / 2
    readonly property bool __handleActive: (handleHover.hovered || pressed || visualFocus) && enabled
    readonly property int __decimals: stepSize > 0 && Math.floor(stepSize) !== stepSize
                                      ? Math.min(6, String(stepSize).split(".")[1].length) : 0

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitHandleWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitHandleHeight + topPadding + bottomPadding)

    topPadding: horizontal ? __margin : 0
    bottomPadding: topPadding
    leftPadding: horizontal ? 0 : __margin
    rightPadding: leftPadding

    handle: SelectionSliderHandle {
        x: control.leftPadding + (control.horizontal ? control.visualPosition * (control.availableWidth - width)
                                                     : (control.availableWidth - width) / 2)
        y: control.topPadding + (control.horizontal ? (control.availableHeight - height) / 2
                                                    : control.visualPosition * (control.availableHeight - height))
        token: control.__t
        active: control.__handleActive
        sliderHovered: control.hovered
        enabled: control.enabled

        HoverHandler {
            id: handleHover
        }

        SelectionValueTip {
            token: control.__t
            shown: control.tooltipVisible && (control.tooltipOpen || control.__handleActive && !control.visualFocus || control.pressed)
            text: control.value.toFixed(control.__decimals)
            x: (parent.width - width) / 2
            y: -height - 4
            z: 10
        }
    }

    background: Item {
        implicitWidth: control.horizontal ? 200 : control.__strip
        implicitHeight: control.horizontal ? control.__strip : 200
        x: control.leftPadding + (control.horizontal ? 0 : (control.availableWidth - width) / 2)
        y: control.topPadding + (control.horizontal ? (control.availableHeight - height) / 2 : 0)
        width: control.horizontal ? control.availableWidth : implicitWidth
        height: control.horizontal ? implicitHeight : control.availableHeight

        // The rail runs between the centers of the two extreme handle positions.
        readonly property real inset: control.handle ? (control.horizontal ? control.handle.width : control.handle.height) / 2 : 0

        Rectangle {
            id: rail
            x: control.horizontal ? parent.inset : control.__railSize
            y: control.horizontal ? control.__railSize : parent.inset
            width: control.horizontal ? parent.width - 2 * parent.inset : control.__railSize
            height: control.horizontal ? control.__railSize : parent.height - 2 * parent.inset
            radius: control.__t.borderRadiusXS
            color: control.hovered && control.enabled ? control.__t.colorFillSecondary : control.__t.colorFillTertiary
            Behavior on color { ColorAnimation { duration: control.__t.motionDurationMid } }

            // The track grows from the start: left (right when mirrored), or bottom when vertical.
            Rectangle {
                readonly property real extent: control.horizontal ? rail.width : rail.height
                x: control.horizontal ? (control.mirrored ? rail.width - width : 0) : 0
                y: control.horizontal ? 0 : rail.height - height
                width: control.horizontal ? control.position * extent : rail.width
                height: control.horizontal ? rail.height : control.position * extent
                radius: rail.radius
                color: !control.enabled ? control.__t.colorBgContainerDisabled
                     : control.hovered ? control.__t.colorPrimaryBorderHover : control.__t.colorPrimaryBorder
                Behavior on color { ColorAnimation { duration: control.__t.motionDurationMid } }
            }
        }
    }
}
