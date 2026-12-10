// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd's time panel (date-picker/style/panel.js): hour, minute and second
// columns (and AM / PM for 12-hour times) of PickerTimeColumn, paddingXXS
// from the top and bottom, split by lineWidth colorSplit borders. Inside a
// date-time panel it has a header with the time in fontWeightStrong and
// matches the date panel's height; alone it is timeColumnHeight (8 cells)
// high, paddingXXS lower. Clicking a cell emits picked() with `value`
// moved to that hour, minute, second or half of the day.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    // The time on show (a Date; null shows nothing selected).
    property var value: null
    // The day used when `value` is null.
    property var baseDate: new Date()
    property bool showHour: true
    property bool showMinute: true
    property bool showSecond: true
    property bool use12Hours
    property int hourStep: 1
    property int minuteStep: 1
    property int secondStep: 1
    // function() -> [hours], function(hour) -> [minutes],
    // function(hour, minute) -> [seconds] that cannot be picked.
    property var disabledHours: null
    property var disabledMinutes: null
    property var disabledSeconds: null
    // Date-time panels: a header with `title` and the date panel's height.
    property bool showHeader
    property string title
    property real contentHeight: 28 * 8
    property real topPadding: showHeader ? 0 : token.paddingXXS
    property bool mirrored
    // The keyboard's column (index into `columns`), tinted like antd's
    // active column; -1 for none.
    property int activeColumn: -1
    // "hour", "minute", "second" and "meridiem", as shown.
    readonly property var columns: __columns

    signal picked(var date)

    readonly property bool __valid: value instanceof Date && !isNaN(value.getTime())
    readonly property int __hour: __valid ? value.getHours() : -1
    readonly property int __minute: __valid ? value.getMinutes() : -1
    readonly property int __second: __valid ? value.getSeconds() : -1
    readonly property real __columnWidth: token.controlHeightLG * 1.4
    readonly property real __headerHeight: showHeader ? header.implicitHeight : 0

    function __pad(n: int): string {
        return n < 10 ? "0" + n : String(n)
    }
    function __list(fn: var, a: int, b: int): var {
        if (typeof fn !== "function")
            return []
        const r = fn(a, b)
        return r !== null && r !== undefined && typeof r.length === "number" ? Array.prototype.slice.call(r) : []
    }
    function __cells(count: int, step: int, disabled: var, label: var): var {
        const out = []
        for (let v = 0; v < count; v += Math.max(1, step))
            out.push({ value: v, label: label(v), disabled: disabled.indexOf(v) >= 0 })
        return out
    }

    readonly property var __hourCells: {
        const disabled = __list(disabledHours, 0, 0)
        if (!use12Hours)
            return __cells(24, hourStep, disabled, h => __pad(h))
        // 12-hour clocks show 12, 01, ..., 11 for the half of the day on show.
        const pm = __hour >= 12
        return __cells(12, hourStep, disabled.map(h => pm ? h - 12 : h).filter(h => h >= 0 && h < 12),
                       h => __pad(h === 0 ? 12 : h))
    }
    readonly property var __minuteCells: __cells(60, minuteStep, __list(disabledMinutes, Math.max(__hour, 0), 0), m => __pad(m))
    readonly property var __secondCells: __cells(60, secondStep, __list(disabledSeconds, Math.max(__hour, 0), Math.max(__minute, 0)),
                                                 s => __pad(s))
    readonly property var __meridiemCells: [
        { value: 0, label: Qt.locale().amText || "AM", disabled: false },
        { value: 1, label: Qt.locale().pmText || "PM", disabled: false }
    ]
    readonly property var __columns: {
        const c = []
        if (showHour)
            c.push("hour")
        if (showMinute)
            c.push("minute")
        if (showSecond)
            c.push("second")
        if (use12Hours)
            c.push("meridiem")
        return c
    }

    function __pick(unit: string, v: int) {
        const base = __valid ? value : new Date(baseDate.getFullYear(), baseDate.getMonth(), baseDate.getDate())
        let h = __valid ? value.getHours() : 0
        let m = __valid ? value.getMinutes() : 0
        let s = __valid ? value.getSeconds() : 0
        if (unit === "hour")
            h = use12Hours ? v + (h >= 12 ? 12 : 0) : v
        else if (unit === "minute")
            m = v
        else if (unit === "second")
            s = v
        else
            h = h % 12 + (v === 1 ? 12 : 0)
        picked(new Date(base.getFullYear(), base.getMonth(), base.getDate(), h, m, s))
    }

    implicitWidth: Math.max(__columns.length, 1) * __columnWidth
    implicitHeight: __headerHeight + topPadding + contentHeight

    PickerHeader {
        id: header
        visible: root.showHeader
        width: root.width
        token: root.token
        mirrored: root.mirrored
        hasPrevNext: false
        showSuperPrev: false
        showSuperNext: false
        labels: [{ text: root.title, clickable: false }]
    }

    Repeater {
        model: root.__columns

        PickerTimeColumn {
            id: column
            required property string modelData
            required property int index

            x: root.mirrored ? root.width - (index + 1) * root.__columnWidth : index * root.__columnWidth
            y: root.__headerHeight + root.topPadding + root.token.paddingXXS
            width: root.__columnWidth
            height: root.contentHeight - 2 * root.token.paddingXXS
            token: root.token
            mirrored: root.mirrored
            showBorder: index > 0
            cells: modelData === "hour" ? root.__hourCells
                 : modelData === "minute" ? root.__minuteCells
                 : modelData === "second" ? root.__secondCells : root.__meridiemCells
            selectedValue: modelData === "hour" ? (root.__hour < 0 ? undefined : root.use12Hours ? root.__hour % 12 : root.__hour)
                         : modelData === "minute" ? (root.__minute < 0 ? undefined : root.__minute)
                         : modelData === "second" ? (root.__second < 0 ? undefined : root.__second)
                         : (root.__hour < 0 ? undefined : root.__hour >= 12 ? 1 : 0)
            onPicked: v => root.__pick(column.modelData, v)

            // antd's active column: controlItemBgActive at 20% opacity.
            Rectangle {
                visible: column.index === root.activeColumn
                parent: root
                x: column.x
                y: column.y
                width: column.width
                height: column.height
                color: Qt.rgba(root.token.controlItemBgActive.r, root.token.controlItemBgActive.g,
                               root.token.controlItemBgActive.b, 0.2)
                z: -1
            }

            // The column's start border (columns after the first).
            Rectangle {
                visible: column.showBorder
                parent: root
                x: root.mirrored ? column.x + column.width - width : column.x
                y: column.y
                width: root.token.lineWidth
                height: column.height
                color: root.token.colorSplit
            }
        }
    }
}
