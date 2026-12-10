// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One antd picker panel (date-picker/style/panel.js): a PickerHeader over
// the body of the mode on show — the date grid (week numbers and whole-row
// highlights in week mode), or the month, quarter, year or decade grid.
//
// Clicking a cell of the picker's granularity emits picked(date). The
// header's month and year buttons climb to coarser modes; picking a cell
// there climbs back down (decade -> year -> month -> date, like rc-picker).
// Used by DatePicker and RangePicker (one or two panels) and CalendarView's
// card mode, which changes the metrics.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    required property DateMath math

    // The granularity picked: "date", "week", "month", "quarter" or "year".
    property string picker: "date"
    // The mode on show: the picker's own, or "month", "year" or "decade".
    property string mode: picker
    // A date in the month (year, decade, century) on show.
    property var viewDate: new Date()
    // The value drawn selected.
    property var selected: null
    // A range drawn with the range band (with the hover preview).
    property var rangeStart: null
    property var rangeEnd: null
    // The keyboard cursor, drawn like a hovered cell.
    property var activeDate: null
    property var today: new Date()
    // function(date) returning true for dates that cannot be picked.
    property var disabledDate: null
    property var minDate: null
    property var maxDate: null

    property bool showHeader: true
    property bool showSuperPrev: true
    property bool showPrev: true
    property bool showNext: true
    property bool showSuperNext: true
    property bool mirrored

    // Metrics (-1: the picker panel's, per mode).
    property real bodyPaddingVertical: -1
    property real bodyPaddingHorizontal: -1
    property real contentHeight: -1
    property real weekdayHeight: __rowHeight
    // Two-digit days ("01"), like antd's Calendar.
    property bool padDays

    // The cell under the pointer (or null), for hover previews.
    readonly property var hoverDate: __hoverDate

    signal picked(var date)
    signal panelChanged(var date, string mode)

    property var __hoverDate: null

    readonly property bool __dayMode: mode === "date" || mode === "week"
    readonly property string __unit: mode === "week" ? "date" : mode
    readonly property real __cellWidth: token.controlHeightSM * 1.5
    readonly property real __rowHeight: token.controlHeightSM + 2 * (token.paddingXXS + token.paddingXXS / 2)
    readonly property real __padV: bodyPaddingVertical >= 0 ? bodyPaddingVertical
                                  : __dayMode ? token.paddingXS : 0
    readonly property real __padH: bodyPaddingHorizontal >= 0 ? bodyPaddingHorizontal
                                  : mode === "date" ? token.padding + token.paddingXXS / 2
                                  : mode === "week" ? token.paddingSM : token.paddingXS
    readonly property real __contentHeight: contentHeight >= 0 ? contentHeight
                                          : __dayMode ? weekdayHeight + 6 * __rowHeight
                                          : mode === "quarter" ? token.controlHeightLG * 1.4
                                          : token.controlHeightLG * 1.65 * 4
    readonly property real __headerHeight: showHeader ? header.implicitHeight : 0
    readonly property bool __yearFirst: {
        const f = math.locale ? String(math.locale.dateFormat(Locale.ShortFormat)).trim() : ""
        return f.length > 0 && f[0].toLowerCase() === "y"
    }
    readonly property bool __hasRange: math.isDate(rangeStart) && math.isDate(rangeEnd)

    implicitWidth: 7 * __cellWidth + 2 * (token.padding + token.paddingXXS / 2)
    implicitHeight: __headerHeight + 2 * __padV + __contentHeight

    // ---- Navigation -----------------------------------------------------------

    function shift(direction: int, superStep: bool) {
        let d = viewDate
        switch (mode) {
        case "date":
        case "week":
            d = superStep ? math.addYears(d, direction) : math.addMonths(d, direction)
            break
        case "month":
        case "quarter":
            d = math.addYears(d, direction)
            break
        case "year":
            d = math.addYears(d, 10 * direction)
            break
        default:
            d = math.addYears(d, 100 * direction)
            break
        }
        viewDate = d
        panelChanged(d, mode)
    }

    function setMode(next: string) {
        if (mode === next)
            return
        mode = next
        panelChanged(viewDate, next)
    }

    // The mode after picking a cell in `current` (rc-picker's queues).
    function __nextMode(current: string): string {
        const queues = {
            date: ["decade", "year", "month", "date"],
            week: ["decade", "year", "month", "week"],
            month: ["decade", "year", "month"],
            quarter: ["decade", "year", "quarter"],
            year: ["decade", "year"]
        }
        const queue = queues[picker] || queues.date
        const i = queue.indexOf(current)
        return i >= 0 && i + 1 < queue.length ? queue[i + 1] : ""
    }

    function __isDisabled(d: var): bool {
        if (math.isDate(minDate) && math.compare(d, minDate, "date") < 0)
            return true
        if (math.isDate(maxDate) && math.compare(d, maxDate, "date") > 0)
            return true
        return typeof disabledDate === "function" && !!disabledDate(d)
    }
    // A month (year, ...) cell is disabled when its first and last day are.
    function isDisabledCell(d: var, unit: string): bool {
        if (unit === "date")
            return __isDisabled(d)
        return __isDisabled(math.startOf(d, unit)) && __isDisabled(math.endOf(d, unit))
    }

    function pickCell(d: var) {
        if (isDisabledCell(d, __unit))
            return
        if (mode === picker) {
            picked(d)
            return
        }
        const next = __nextMode(mode)
        if (!next)
            return
        // Keep the month when climbing down from a year or a decade.
        viewDate = mode === "month" || mode === "quarter" ? d
                 : new Date(d.getFullYear(), viewDate.getMonth(), 1)
        mode = next
        panelChanged(viewDate, next)
    }

    function __setHover(d: var, inside: bool) {
        if (inside)
            __hoverDate = d
        else if (math.same(__hoverDate, d, "date"))
            __hoverDate = null
    }

    // ---- Header ---------------------------------------------------------------

    readonly property var __labels: {
        const y = viewDate.getFullYear()
        if (__dayMode) {
            const month = { text: math.locale.monthName(viewDate.getMonth(), Locale.ShortFormat), clickable: true, target: "month" }
            const year = { text: String(y), clickable: true, target: "year" }
            return __yearFirst ? [year, month] : [month, year]
        }
        if (mode === "month" || mode === "quarter")
            return [{ text: String(y), clickable: true, target: "year" }]
        if (mode === "year") {
            const s = math.decadeStart(y)
            return [{ text: s + "-" + (s + 9), clickable: true, target: "decade" }]
        }
        const c = math.centuryStart(y)
        return [{ text: c + "-" + (c + 99), clickable: false, target: "" }]
    }

    PickerHeader {
        id: header
        visible: root.showHeader
        width: root.width
        token: root.token
        mirrored: root.mirrored
        labels: root.__labels
        hasPrevNext: root.__dayMode
        showSuperPrev: root.showSuperPrev
        showPrev: root.showPrev
        showNext: root.showNext
        showSuperNext: root.showSuperNext
        onSuperPrev: root.shift(-1, true)
        onPrev: root.shift(-1, false)
        onNext: root.shift(1, false)
        onSuperNext: root.shift(1, true)
        onLabelClicked: index => {
            const target = root.__labels[index].target
            if (target)
                root.setMode(target)
        }
    }

    // ---- Body -----------------------------------------------------------------

    Item {
        id: body
        x: root.__padH
        y: root.__headerHeight + root.__padV
        width: root.width - 2 * root.__padH
        height: root.__contentHeight

        // x and width of column `col` out of `count` (mirrored for right-to-left),
        // on whole pixels so the bands of neighbouring cells do not leave seams.
        function columnX(col: int, count: int): real {
            const w = width / count
            return root.mirrored ? Math.round(width - (col + 1) * w) : Math.round(col * w)
        }
        function columnWidth(col: int, count: int): real {
            const w = width / count
            return Math.round((col + 1) * w) - Math.round(col * w)
        }
        function rowY(row: int, rowHeight: real, top: real): real {
            return Math.round(top + row * rowHeight)
        }

        // ---- Date and week modes ----
        Item {
            id: days
            anchors.fill: parent
            visible: root.__dayMode

            readonly property bool weeks: root.mode === "week"
            readonly property int columns: weeks ? 8 : 7
            readonly property real rowHeight: (height - root.weekdayHeight) / 6
            readonly property var gridStart: root.math.weekStart(new Date(root.viewDate.getFullYear(),
                                                                           root.viewDate.getMonth(), 1))

            function dateAt(index: int): var {
                return new Date(gridStart.getFullYear(), gridStart.getMonth(), gridStart.getDate() + index)
            }
            // Week rows: "selected" (colorPrimary), "range" (in a week range),
            // "hover" or "".
            function rowState(row: int): string {
                if (!weeks)
                    return ""
                const start = dateAt(row * 7)
                const m = root.math
                if (root.__hasRange) {
                    if (m.same(start, root.rangeStart, "week") || m.same(start, root.rangeEnd, "week"))
                        return "selected"
                    if (m.between(start, root.rangeStart, root.rangeEnd, "week"))
                        return "range"
                } else if (m.same(start, root.selected, "week")) {
                    return "selected"
                }
                if (m.same(start, root.__hoverDate, "week") || m.same(start, root.activeDate, "week"))
                    return "hover"
                return ""
            }
            function rowColor(state: string): color {
                return state === "selected" ? root.token.colorPrimary
                     : state === "range" ? root.token.controlItemBgActive
                     : state === "hover" ? root.token.controlItemBgHover : "transparent"
            }

            // Weekday names: dayjs' weekdaysMin look ("Su", "Mo", ...).
            Repeater {
                model: 7

                Text {
                    required property int index
                    readonly property int day: (root.math.firstDayOfWeek() + index) % 7
                    x: body.columnX(index + (days.weeks ? 1 : 0), days.columns)
                    width: body.columnWidth(index + (days.weeks ? 1 : 0), days.columns)
                    height: root.weekdayHeight
                    text: String(root.math.locale.dayName(day, Locale.ShortFormat)).replace(/\.$/, "").slice(0, 2)
                    font.pixelSize: root.token.fontSize
                    color: root.token.colorText
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // Week numbers (week mode).
            Repeater {
                model: days.weeks ? 6 : 0

                DateCell {
                    id: weekCell
                    required property int index
                    readonly property var date: days.dateAt(index * 7)
                    readonly property string rowState: days.rowState(index)

                    x: body.columnX(0, days.columns)
                    y: body.rowY(index, days.rowHeight, root.weekdayHeight)
                    width: body.columnWidth(0, days.columns)
                    height: body.rowY(index + 1, days.rowHeight, root.weekdayHeight) - y
                    token: root.token
                    mirrored: root.mirrored
                    text: root.math.weekNumber(date)
                    inView: false
                    bandColor: days.rowColor(rowState)
                    bandRoundStart: true
                    textColor: rowState === "selected" ? root.token.colorTextLightSolid : "transparent"

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onContainsMouseChanged: root.__setHover(weekCell.date, containsMouse)
                        onClicked: root.pickCell(weekCell.date)
                    }
                }
            }

            Repeater {
                model: 42

                DateCell {
                    id: dayCell
                    required property int index
                    readonly property int row: Math.floor(index / 7)
                    readonly property int column: index % 7
                    readonly property var date: days.dateAt(index)
                    readonly property string rowState: days.rowState(row)
                    readonly property bool rangeMode: root.__hasRange && !days.weeks

                    x: body.columnX(column + (days.weeks ? 1 : 0), days.columns)
                    y: body.rowY(row, days.rowHeight, root.weekdayHeight)
                    width: body.columnWidth(column + (days.weeks ? 1 : 0), days.columns)
                    height: body.rowY(row + 1, days.rowHeight, root.weekdayHeight) - y
                    token: root.token
                    mirrored: root.mirrored
                    text: (root.padDays && date.getDate() < 10 ? "0" : "") + date.getDate()
                    inView: date.getMonth() === root.viewDate.getMonth()
                    today: root.math.same(date, root.today, "date")
                    disabled: root.__isDisabled(date)
                    selected: !days.weeks && !rangeMode && root.math.same(date, root.selected, "date")
                    hovered: !days.weeks && (dayMouse.containsMouse || root.math.same(date, root.activeDate, "date"))
                    rangeStart: rangeMode && root.math.same(date, root.rangeStart, "date")
                    rangeEnd: rangeMode && root.math.same(date, root.rangeEnd, "date")
                    inRange: rangeMode && !rangeStart && !rangeEnd
                             && root.math.between(date, root.rangeStart, root.rangeEnd, "date")
                    bandColor: days.weeks ? days.rowColor(rowState) : "transparent"
                    bandRoundEnd: days.weeks && column === 6
                    textColor: rowState === "selected" ? root.token.colorTextLightSolid : "transparent"

                    MouseArea {
                        id: dayMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: dayCell.disabled ? Qt.ForbiddenCursor : Qt.PointingHandCursor
                        onContainsMouseChanged: {
                            if (!dayCell.disabled)
                                root.__setHover(dayCell.date, containsMouse)
                        }
                        onClicked: root.pickCell(dayCell.date)
                    }
                }
            }
        }

        // ---- Month, quarter, year and decade modes ----
        Item {
            id: units
            anchors.fill: parent
            visible: !root.__dayMode

            readonly property int columns: root.mode === "quarter" ? 4 : 3
            readonly property int rows: root.mode === "quarter" ? 1 : 4
            readonly property real rowHeight: height / rows
            readonly property int year: root.viewDate.getFullYear()

            function dateAt(index: int): var {
                switch (root.mode) {
                case "month":
                    return new Date(year, index, 1)
                case "quarter":
                    return new Date(year, index * 3, 1)
                case "year":
                    return new Date(root.math.decadeStart(year) - 1 + index, 0, 1)
                default:
                    return new Date(root.math.centuryStart(year) - 10 + 10 * index, 0, 1)
                }
            }
            function textAt(index: int, d: var): string {
                switch (root.mode) {
                case "month":
                    return root.math.locale.monthName(index, Locale.ShortFormat)
                case "quarter":
                    return "Q" + (index + 1)
                case "year":
                    return String(d.getFullYear())
                default:
                    return d.getFullYear() + "-" + (d.getFullYear() + 9)
                }
            }

            Repeater {
                model: root.__dayMode ? 0 : units.columns * units.rows

                DateCell {
                    id: unitCell
                    required property int index
                    readonly property var date: units.dateAt(index)
                    readonly property bool rangeMode: root.__hasRange && root.mode === root.picker

                    x: body.columnX(index % units.columns, units.columns)
                    y: body.rowY(Math.floor(index / units.columns), units.rowHeight, 0)
                    width: body.columnWidth(index % units.columns, units.columns)
                    height: body.rowY(Math.floor(index / units.columns) + 1, units.rowHeight, 0) - y
                    token: root.token
                    mirrored: root.mirrored
                    text: units.textAt(index, date)
                    inView: root.mode === "month" || root.mode === "quarter" || (index > 0 && index < 11)
                    innerWidth: root.mode === "decade" ? 0 : root.token.controlHeightLG * 1.5
                    innerPadding: root.token.paddingXS / 2
                    showBand: root.mode !== "decade"
                    today: root.math.same(date, root.today, root.__unit)
                    disabled: root.isDisabledCell(date, root.__unit)
                    selected: !rangeMode && root.math.same(date, root.selected, root.__unit)
                    hovered: unitMouse.containsMouse || root.math.same(date, root.activeDate, root.__unit)
                    rangeStart: rangeMode && root.math.same(date, root.rangeStart, root.__unit)
                    rangeEnd: rangeMode && root.math.same(date, root.rangeEnd, root.__unit)
                    inRange: rangeMode && !rangeStart && !rangeEnd
                             && root.math.between(date, root.rangeStart, root.rangeEnd, root.__unit)

                    MouseArea {
                        id: unitMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: unitCell.disabled ? Qt.ForbiddenCursor : Qt.PointingHandCursor
                        onContainsMouseChanged: {
                            if (!unitCell.disabled)
                                root.__setHover(unitCell.date, containsMouse)
                        }
                        onClicked: root.pickCell(unitCell.date)
                    }
                }
            }
        }
    }
}
