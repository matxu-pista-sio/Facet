// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Slider.
//
//     Slider { from: 0; to: 100; value: 30; stepSize: 1 }
//     Slider { orientation: Qt.Vertical; height: 200 }
//     Slider { from: 0; to: 100; value: 37; marks: { 0: "0°C", 26: "26°C", 37: "37°C", 100: "100°C" } }
//     Slider { to: 100; stepSize: 10; dots: true }
//     Slider { to: 100; marks: { 0: "A", 50: "B", 100: "C" }; snapMode: Slider.SnapAlways }  // marks only
//
// A 4px colorFillTertiary rail with a colorPrimaryBorder track, the 10px
// handle with its 2px ring that grows while hovered, pressed or focused,
// and antd's value tooltip above the handle while hovered or dragged.
// Sizes and colors follow antd's slider/style/index.js.
//
// marks: antd's { value: label } object (a label may be { label, color,
// bold }), or an array of { value, label, color, bold }; each mark gets a
// dot and a label under the rail (beside it when vertical); clicking a
// label moves the handle there. dots: a dot at every step. included: false
// drops the track and the in-range colors. With marks, stepSize 0 and a
// snapMode other than NoSnap, values snap to the marks (antd step={null});
// the arrow keys then move from mark to mark.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant
import "slidermarks.js" as Marks

T.Slider {
    id: control

    // antd's `tooltip` prop: `tooltipVisible: false` never shows the value
    // tooltip, `tooltipOpen: true` always shows it (antd tooltip.open). Facet
    // additions; `import Facet.Ant` makes them known to qmllint.
    property bool tooltipVisible: true
    property bool tooltipOpen: false
    // antd's marks, dots and included (Facet additions, see above).
    property var marks
    property bool dots: false
    property bool included: true

    readonly property AntToken __t: Ant.token
    readonly property real __railSize: 4
    readonly property real __strip: __railSize * 3
    // antd's margin around the 12px strip: (controlHeight - handleSize) / 2.
    readonly property real __margin: (__t.controlHeight - __t.controlHeightLG / 4) / 2
    readonly property bool __handleActive: (handleHover.hovered || pressed || visualFocus) && enabled
    readonly property int __decimals: stepSize > 0 && Math.floor(stepSize) !== stepSize
                                      ? Math.min(6, String(stepSize).split(".")[1].length) : 0

    readonly property var __marks: Marks.parse(marks, from, to)
    readonly property bool __hasMarks: __marks.length > 0
    readonly property bool __snapsToMarks: __hasMarks && stepSize === 0 && snapMode !== T.Slider.NoSnap
    // Room for the mark labels: below the strip (marginPartWithMark =
    // controlHeightLG - handleSize), or beside it when vertical.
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

    function __moveTo(v) {
        if (v !== control.value) {
            control.value = v
            control.moved()
        }
    }

    onMoved: {
        if (__snapsToMarks && pressed && snapMode === T.Slider.SnapAlways)
            value = Marks.nearest(__marks, value)
    }
    onPressedChanged: {
        if (__snapsToMarks && !pressed)
            __moveTo(Marks.nearest(__marks, value))
    }
    // Snapping to marks: the arrow keys go from mark to mark.
    Keys.onPressed: event => {
        if (!control.__snapsToMarks)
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
        // Towards `to` for dir > 0, whichever way the range runs.
        const target = control.value + dir * (control.to >= control.from ? 1 : -1)
        control.__moveTo(Marks.step(control.__marks, control.value, target))
        event.accepted = true
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitHandleWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitHandleHeight + topPadding + bottomPadding)

    topPadding: horizontal ? __margin : 0
    bottomPadding: horizontal && __hasMarks ? __t.controlHeightLG - __t.controlHeightLG / 4 : topPadding
    leftPadding: horizontal ? 0 : (__hasMarks && mirrored ? Math.max(__margin, __labelSpace) : __margin)
    rightPadding: horizontal ? 0 : (__hasMarks && !mirrored ? Math.max(__margin, __labelSpace) : __margin)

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
                visible: control.included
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

        SelectionSliderMarks {
            visible: control.__hasMarks || control.dots
            anchors.fill: parent
            token: control.__t
            marks: control.__marks
            dotValues: visible ? Marks.dotValues(control.__marks, control.dots, control.from, control.to, control.stepSize) : []
            from: control.from
            to: control.to
            low: control.from
            high: control.value
            included: control.included
            horizontal: control.horizontal
            mirrored: control.mirrored
            sliderHovered: control.hovered
            inset: parent.inset
        }
    }
}
