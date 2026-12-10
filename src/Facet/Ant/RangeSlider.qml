// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Slider with `range`: two handles and the track between them.
//
//     RangeSlider { from: 0; to: 100; first.value: 20; second.value: 50; stepSize: 1 }
//     RangeSlider { to: 100; first.value: 26; second.value: 37; marks: { 0: "0°C", 26: "26°C", 37: "37°C", 100: "100°C" } }
//
// Same rail, track, handles, value tooltips, marks, dots and included as
// Slider; marks between the two handles are the active ones.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant
import "slidermarks.js" as Marks

T.RangeSlider {
    id: control

    // antd's `tooltip` prop: `tooltipVisible: false` never shows the value
    // tooltip, `tooltipOpen: true` always shows it (antd tooltip.open). Facet
    // additions; `import Facet.Ant` makes them known to qmllint.
    property bool tooltipVisible: true
    property bool tooltipOpen: false
    // antd's marks, dots and included (Facet additions, see Slider).
    property var marks
    property bool dots: false
    property bool included: true

    readonly property AntToken __t: Ant.token
    readonly property real __railSize: 4
    readonly property real __strip: __railSize * 3
    readonly property real __margin: (__t.controlHeight - __t.controlHeightLG / 4) / 2
    readonly property int __decimals: stepSize > 0 && Math.floor(stepSize) !== stepSize
                                      ? Math.min(6, String(stepSize).split(".")[1].length) : 0

    readonly property var __marks: Marks.parse(marks, from, to)
    readonly property bool __hasMarks: __marks.length > 0
    readonly property bool __snapsToMarks: __hasMarks && stepSize === 0 && snapMode !== T.RangeSlider.NoSnap
    readonly property real __labelSpace: {
        let w = 0
        for (const m of __marks)
            w = Math.max(w, markMetrics.advanceWidth(m.label))
        return Math.ceil(w) + __t.controlHeightLG / 8
    }

    FontMetrics {
        id: markMetrics
        font.pixelSize: control.__t.fontSize
        font.weight: control.__t.fontWeightStrong
    }

    function __snapNode(node) {
        const v = Marks.nearest(control.__marks, node.value)
        if (v !== node.value) {
            node.value = v
            node.moved()
        }
    }

    first.onMoved: {
        if (__snapsToMarks && first.pressed && snapMode === T.RangeSlider.SnapAlways)
            first.value = Marks.nearest(__marks, first.value)
    }
    second.onMoved: {
        if (__snapsToMarks && second.pressed && snapMode === T.RangeSlider.SnapAlways)
            second.value = Marks.nearest(__marks, second.value)
    }
    first.onPressedChanged: {
        if (__snapsToMarks && !first.pressed)
            __snapNode(first)
    }
    second.onPressedChanged: {
        if (__snapsToMarks && !second.pressed)
            __snapNode(second)
    }
    // Snapping to marks: the arrow keys move the focused handle from mark to mark.
    Keys.onPressed: event => {
        if (!control.__snapsToMarks)
            return
        const node = control.first.handle && control.first.handle.activeFocus ? control.first
                   : control.second.handle && control.second.handle.activeFocus ? control.second : null
        if (!node)
            return
        let dir = 0
        if (event.key === Qt.Key_Right || event.key === Qt.Key_Up)
            dir = 1
        else if (event.key === Qt.Key_Left || event.key === Qt.Key_Down)
            dir = -1
        if (dir === 0)
            return
        if (control.horizontal && control.mirrored && (event.key === Qt.Key_Right || event.key === Qt.Key_Left))
            dir = -dir
        const target = node.value + dir * (control.to >= control.from ? 1 : -1)
        const v = Marks.step(control.__marks, node.value, target)
        if (v !== node.value) {
            node.value = v
            node.moved()
        }
        event.accepted = true
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            first.implicitHandleWidth + leftPadding + rightPadding,
                            second.implicitHandleWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             first.implicitHandleHeight + topPadding + bottomPadding,
                             second.implicitHandleHeight + topPadding + bottomPadding)

    topPadding: horizontal ? __margin : 0
    bottomPadding: horizontal && __hasMarks ? __t.controlHeightLG - __t.controlHeightLG / 4 : topPadding
    leftPadding: horizontal ? 0 : (__hasMarks && mirrored ? Math.max(__margin, __labelSpace) : __margin)
    rightPadding: horizontal ? 0 : (__hasMarks && !mirrored ? Math.max(__margin, __labelSpace) : __margin)

    first.handle: SelectionSliderHandle {
        x: control.leftPadding + (control.horizontal ? control.first.visualPosition * (control.availableWidth - width)
                                                     : (control.availableWidth - width) / 2)
        y: control.topPadding + (control.horizontal ? (control.availableHeight - height) / 2
                                                    : control.first.visualPosition * (control.availableHeight - height))
        token: control.__t
        active: (firstHover.hovered || control.first.pressed || activeFocus && control.visualFocus) && control.enabled
        sliderHovered: control.hovered
        enabled: control.enabled

        HoverHandler {
            id: firstHover
        }

        SelectionValueTip {
            token: control.__t
            shown: control.tooltipVisible && (control.tooltipOpen || firstHover.hovered && control.enabled || control.first.pressed)
            text: control.first.value.toFixed(control.__decimals)
            x: (parent.width - width) / 2
            y: -height - 4
            z: 10
        }
    }

    second.handle: SelectionSliderHandle {
        x: control.leftPadding + (control.horizontal ? control.second.visualPosition * (control.availableWidth - width)
                                                     : (control.availableWidth - width) / 2)
        y: control.topPadding + (control.horizontal ? (control.availableHeight - height) / 2
                                                    : control.second.visualPosition * (control.availableHeight - height))
        token: control.__t
        active: (secondHover.hovered || control.second.pressed || activeFocus && control.visualFocus) && control.enabled
        sliderHovered: control.hovered
        enabled: control.enabled

        HoverHandler {
            id: secondHover
        }

        SelectionValueTip {
            token: control.__t
            shown: control.tooltipVisible && (control.tooltipOpen || secondHover.hovered && control.enabled || control.second.pressed)
            text: control.second.value.toFixed(control.__decimals)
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

        readonly property real inset: control.first.handle ? (control.horizontal ? control.first.handle.width : control.first.handle.height) / 2 : 0

        Rectangle {
            id: rail
            x: control.horizontal ? parent.inset : control.__railSize
            y: control.horizontal ? control.__railSize : parent.inset
            width: control.horizontal ? parent.width - 2 * parent.inset : control.__railSize
            height: control.horizontal ? control.__railSize : parent.height - 2 * parent.inset
            radius: control.__t.borderRadiusXS
            color: control.hovered && control.enabled ? control.__t.colorFillSecondary : control.__t.colorFillTertiary
            Behavior on color { ColorAnimation { duration: control.__t.motionDurationMid } }

            Rectangle {
                visible: control.included
                readonly property real extent: control.horizontal ? rail.width : rail.height
                readonly property real lo: Math.min(control.first.visualPosition, control.second.visualPosition)
                readonly property real hi: Math.max(control.first.visualPosition, control.second.visualPosition)
                x: control.horizontal ? lo * extent : 0
                y: control.horizontal ? 0 : lo * extent
                width: control.horizontal ? (hi - lo) * extent : rail.width
                height: control.horizontal ? rail.height : (hi - lo) * extent
                radius: rail.radius
                color: !control.enabled ? control.__t.colorBgContainerDisabled
                     : control.hovered ? control.__t.colorPrimaryBorderHover : control.__t.colorPrimaryBorder
                Behavior on color { ColorAnimation { duration: control.__t.motionDurationMid } }
            }
        }

        SelectionSliderMarks {
            visible: control.__hasMarks || control.dots
            anchors.fill: parent
            token: control.__t
            marks: control.__marks
            dotValues: visible ? Marks.dotValues(control.__marks, control.dots, control.from, control.to, control.stepSize) : []
            from: control.from
            to: control.to
            low: control.first.value
            high: control.second.value
            included: control.included
            horizontal: control.horizontal
            mirrored: control.mirrored
            sliderHovered: control.hovered
            inset: parent.inset
        }
    }
}
