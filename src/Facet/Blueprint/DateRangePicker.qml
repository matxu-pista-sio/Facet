// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint DateRangePicker (@blueprintjs/datetime, spec section 38): two
// months side by side for picking a range of days, with range shortcuts and
// a preview of the next range under the mouse.
//
//     DateRangePicker { onChanged: range => console.log(range[0], range[1]) }
//     DateRangePicker { value: [new Date(2026, 11, 8), new Date(2026, 11, 17)]; highlightCurrentDay: true }
//     DateRangePicker { singleMonthOnly: true; shortcuts: false }
//     DateRangePicker { contiguousCalendarMonths: false }   // each month moves on its own
//     DateRangePicker { timePrecision: "minute" }           // a TimePicker under each month
//     DateRangePicker {
//         shortcuts: [ { label: "Q1 2027", dateRange: [new Date(2027, 0, 1), new Date(2027, 2, 31)] } ]
//     }
//
// `value` is [start, end]; either may be null while a range is being picked.
// The first click starts a range, the second ends it (in either order);
// clicking a boundary again clears it. A one-day range needs
// allowSingleDayRange. Days of other months are hidden, like Blueprint.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint
import "DateUtils.js" as DateUtils

T.Control {
    id: control

    // [start, end]: JS Dates or nulls.
    property var value: [null, null]
    // The month shown on the left first.
    property var initialMonth: null
    property var minDate: DateUtils.defaultMinDate()
    property var maxDate: DateUtils.defaultMaxDate()
    property bool allowSingleDayRange
    // Show consecutive months (moving together), or two independent ones.
    property bool contiguousCalendarMonths: true
    property bool singleMonthOnly
    // true for Blueprint's ranges (Past week, Past month, ...), or an array
    // of { label, dateRange: [start, end], includeTime }.
    property var shortcuts: true
    property int selectedShortcutIndex: -1
    property bool highlightCurrentDay
    property bool reverseMonthAndYearMenus
    property bool showWeekNumbers
    // "" (no time), "minute", "second" or "millisecond": a TimePicker per boundary.
    property string timePrecision: ""
    property bool useAmPm
    // "start" or "end" to always change that boundary (DateRangeInput), or "".
    property string boundaryToModify: ""

    // The months on display.
    property int leftYear
    property int leftMonth
    property int rightYear
    property int rightMonth

    signal changed(var range)
    // The range a click on `day` would select (null when the mouse leaves a day).
    signal hoverChanged(var range, var day, string boundary)
    signal shortcutChanged(var shortcut, int index)

    readonly property bool dark: Blueprint.dark
    readonly property bool __single: singleMonthOnly || DateUtils.isSameMonth(minDate, maxDate)
    readonly property int __minMonth: DateUtils.monthIndex(minDate.getFullYear(), minDate.getMonth())
    readonly property int __maxMonth: DateUtils.monthIndex(maxDate.getFullYear(), maxDate.getMonth())
    // An array set from C++ or createObject() arrives as an array-like list.
    readonly property bool __hasShortcuts: shortcuts === true || (!!shortcuts && shortcuts.length > 0)
    readonly property var __shortcutList: shortcuts === true
        ? DateUtils.defaultShortcuts(allowSingleDayRange, timePrecision.length > 0, false)
        : !!shortcuts && shortcuts.length > 0 ? Array.from(shortcuts) : []
    property var __hoverValue: null
    // The times of the two boundaries (Blueprint keeps them apart from the days).
    property var __time: [null, null]
    property bool __updating

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 4
    font.pixelSize: Tokens.fontSize

    function __setLeft(index: int) {
        leftYear = Math.floor(index / 12)
        leftMonth = index % 12
    }
    function __setRight(index: int) {
        rightYear = Math.floor(index / 12)
        rightMonth = index % 12
    }
    function __left(): int { return DateUtils.monthIndex(leftYear, leftMonth) }
    function __right(): int { return DateUtils.monthIndex(rightYear, rightMonth) }
    function __monthOf(d: var): int { return DateUtils.monthIndex(d.getFullYear(), d.getMonth()) }

    // Shows `left` on the left (and the next month on the right when contiguous).
    function __showLeft(left: int) {
        if (!__single)
            left = Math.min(left, __maxMonth - 1)
        left = Math.max(left, __minMonth)
        __setLeft(left)
        if (contiguousCalendarMonths || __single || __right() <= left)
            __setRight(left + 1)
    }
    function __showRight(right: int) {
        right = Math.max(Math.min(right, __maxMonth), __minMonth + 1)
        __setRight(right)
        if (contiguousCalendarMonths || __left() >= right)
            __setLeft(right - 1)
    }

    // Blueprint's getInitialMonth.
    function __initialLeft(): int {
        const today = new Date()
        const months = d => __monthOf(d)
        const lastShown = d => !__single && DateUtils.isSameMonth(d, maxDate)
        if (DateUtils.isValid(initialMonth))
            return months(initialMonth) - (lastShown(initialMonth) ? 1 : 0)
        if (DateUtils.isValid(value[0]))
            return months(value[0]) - (lastShown(value[0]) ? 1 : 0)
        if (DateUtils.isValid(value[1]))
            return months(value[1]) - (DateUtils.isSameMonth(value[1], minDate) ? 0 : 1)
        if (DateUtils.isDayInRange(today, minDate, maxDate))
            return months(today) - (lastShown(today) ? 1 : 0)
        const between = DateUtils.dateBetween(minDate, maxDate)
        return months(between) - (lastShown(between) ? 1 : 0)
    }

    // Keeps the boundaries in view when the range changes from outside or
    // from a shortcut (Blueprint's useContiguousCalendarViews).
    function __follow(range: var, previous: var) {
        const start = DateUtils.isValid(range[0]) ? __monthOf(range[0]) : null
        const end = DateUtils.isValid(range[1]) ? __monthOf(range[1]) : null
        const left = __left()
        const shown = m => m === left || (!__single && m === __right())
        if (start === null && end === null)
            return
        if (start === null || end === null) {
            const m = start === null ? end : start
            if (!shown(m))
                start === null ? __showLeft(m - (__single ? 0 : 1)) : __showLeft(m)
            return
        }
        if (start === end) {
            if (!shown(start))
                __showLeft(start)
        } else if (DateUtils.isValid(previous[0]) && DateUtils.isSameDay(previous[0], range[0])) {
            // The end changed: show it on the right.
            __showLeft(__single ? end : end - 1)
        } else {
            __showLeft(start)
        }
    }

    function __setRange(range: var, times: var): var {
        const next = [DateUtils.isValid(range[0]) ? DateUtils.getDateTime(range[0], times[0]) : null,
                      DateUtils.isValid(range[1]) ? DateUtils.getDateTime(range[1], times[1]) : null]
        const previous = value
        __time = [times[0], times[1]]
        __updating = true
        value = next
        __updating = false
        changed(next)
        return previous
    }

    // Selects like a click on `day`.
    function selectDay(day: var) {
        if (!DateUtils.isDayInRange(day, minDate, maxDate))
            return
        const next = DateUtils.nextRangeState(value, day, allowSingleDayRange, boundaryToModify)
        __hoverValue = next.range
        __setRange(next.range, __time)
    }

    function __pickShortcut(index: int) {
        const shortcut = __shortcutList[index]
        const range = shortcut.dateRange
        const previous = __setRange(range, shortcut.includeTime ? [range[0], range[1]] : __time)
        selectedShortcutIndex = index
        __follow(value, previous)
        shortcutChanged(shortcut, index)
    }

    function __setTime(index: int, time: var) {
        // A time before any day: the other boundary's day, or today.
        let day = value[index]
        if (!DateUtils.isValid(day)) {
            const other = value[1 - index]
            day = !DateUtils.isValid(other) ? new Date()
                : allowSingleDayRange ? other : DateUtils.addDays(other, index === 0 ? -1 : 1)
        }
        const range = [value[0], value[1]]
        range[index] = DateUtils.getDateTime(day, time)
        const times = [__time[0], __time[1]]
        times[index] = time
        __time = times
        __updating = true
        value = range
        __updating = false
        changed(range)
    }

    function __hover(day: var) {
        const next = DateUtils.nextRangeState(value, day, allowSingleDayRange, boundaryToModify)
        __hoverValue = next.range
        hoverChanged(next.range, day, next.boundary)
    }

    // Keyboard focus that leaves a month moves to the other month or scrolls.
    function __focusMoved(view: var, date: var) {
        const m = __monthOf(date)
        if (m === __left()) {
            if (view !== leftView) {
                leftView.focusDate = date
                leftView.focusGrid()
            }
        } else if (!__single && m === __right()) {
            if (view !== rightView) {
                rightView.focusDate = date
                rightView.focusGrid()
            }
        } else if (m < __left()) {
            __showLeft(m)
            leftView.focusDate = date
            leftView.focusGrid()
        } else {
            __showRight(m)
            const target = __single ? leftView : rightView
            target.focusDate = date
            target.focusGrid()
        }
    }

    Component.onCompleted: {
        __time = [value[0], value[1]]
        __showLeft(__initialLeft())
    }
    onValueChanged: {
        if (__updating)
            return
        __time = [value[0], value[1]]
        __follow(value, [null, null])
    }

    background: Rectangle {
        color: Tokens.of(control.dark).popover
        radius: Tokens.radius
    }

    contentItem: Row {
        // Positioners follow `mirrored` exactly once, whatever set it.
        LayoutMirroring.enabled: control.mirrored
        LayoutMirroring.childrenInherit: true

        DateShortcuts {
            visible: control.__hasShortcuts
            shortcuts: control.__shortcutList
            selectedIndex: control.selectedShortcutIndex
            minDate: control.minDate
            maxDate: control.maxDate
            dark: control.dark
            font: control.font
            onActivated: index => control.__pickShortcut(index)
        }

        // The vertical divider, 4px from everything around it.
        Item {
            visible: control.__hasShortcuts
            width: 9
            height: content.height
            Rectangle {
                x: 4
                y: 4
                width: 1
                height: parent.height - 8
                color: Tokens.of(control.dark).divider
            }
        }

        Column {
            id: content

            Row {
                id: calendars

                DateMonthView {
                    id: leftView
                    objectName: "leftMonthView"
                    year: control.leftYear
                    month: control.leftMonth
                    navigation: control.__single || !control.contiguousCalendarMonths ? "both" : "previous"
                    lastMonth: control.__single ? control.__maxMonth : control.__maxMonth - 1
                    rangeMode: true
                    hideOutsideDays: true
                    range: control.value
                    hoverRange: control.__hoverValue
                    locale: control.locale
                    minDate: control.minDate
                    maxDate: control.maxDate
                    font: control.font
                    mirrored: control.mirrored
                    highlightCurrentDay: control.highlightCurrentDay
                    showWeekNumbers: control.showWeekNumbers
                    reverseMonthAndYearMenus: control.reverseMonthAndYearMenus
                    onDayClicked: date => control.selectDay(date)
                    onDayEntered: date => control.__hover(date)
                    onDayExited: date => {
                        control.__hoverValue = null
                        control.hoverChanged(null, date, "")
                    }
                    onMonthRequested: (year, month) => control.__showLeft(DateUtils.monthIndex(year, month))
                    onFocusMoved: date => control.__focusMoved(leftView, date)
                }

                DateMonthView {
                    id: rightView
                    objectName: "rightMonthView"
                    visible: !control.__single
                    year: control.rightYear
                    month: control.rightMonth
                    navigation: control.contiguousCalendarMonths ? "next" : "both"
                    firstMonth: control.__minMonth + 1
                    rangeMode: true
                    hideOutsideDays: true
                    range: control.value
                    hoverRange: control.__hoverValue
                    locale: control.locale
                    minDate: control.minDate
                    maxDate: control.maxDate
                    font: control.font
                    mirrored: control.mirrored
                    highlightCurrentDay: control.highlightCurrentDay
                    showWeekNumbers: control.showWeekNumbers
                    reverseMonthAndYearMenus: control.reverseMonthAndYearMenus
                    onDayClicked: date => control.selectDay(date)
                    onDayEntered: date => control.__hover(date)
                    onDayExited: date => {
                        control.__hoverValue = null
                        control.hoverChanged(null, date, "")
                    }
                    onMonthRequested: (year, month) => control.__showRight(DateUtils.monthIndex(year, month))
                    onFocusMoved: date => control.__focusMoved(rightView, date)
                }
            }

            // A TimePicker per boundary, centered under each month (stacked
            // under a single month), 4px above and below their boxes.
            Grid {
                id: timePickers

                readonly property bool stacked: control.__single
                visible: control.timePrecision.length > 0
                columns: stacked ? 1 : 2
                topPadding: 4
                bottomPadding: 4
                rowSpacing: 8

                Repeater {
                    model: 2
                    delegate: Item {
                        id: slot
                        required property int index
                        width: timePickers.stacked ? calendars.width : calendars.width / 2
                        height: picker.height

                        TimePicker {
                            id: picker
                            x: (slot.width - width) / 2
                            precision: control.timePrecision.length > 0 ? control.timePrecision : "minute"
                            useAmPm: control.useAmPm
                            value: control.value[slot.index]
                            onChanged: time => control.__setTime(slot.index, time)
                        }
                    }
                }
            }
        }
    }
}
