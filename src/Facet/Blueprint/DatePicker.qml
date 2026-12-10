// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint DatePicker (@blueprintjs/datetime, spec section 38): a month
// calendar with month and year menus, and optional shortcuts, time picker
// and Today / Clear actions.
//
//     DatePicker { onChanged: (date, isUserChange) => console.log(date) }
//     DatePicker { value: new Date(2026, 11, 10); highlightCurrentDay: true; showActionsBar: true }
//     DatePicker { shortcuts: true }                     // Today, Yesterday, 1 week ago, ...
//     DatePicker { shortcuts: [ { label: "Launch", date: new Date(2027, 2, 1) } ] }
//     DatePicker { timePrecision: "minute" }             // a TimePicker under the month
//     DatePicker { minDate: new Date(2026, 0, 1); maxDate: new Date(2026, 11, 31) }
//
// `value` is a JS Date or null. Clicking the selected day clears it (unless
// canClearSelection is false). Like Blueprint, showing another month moves
// the selection along, with changed(date, false); clicks, the time picker,
// shortcuts and the actions emit changed(date, true). The Qt `locale` sets
// the month and day names and the first day of the week. Keyboard: Tab to
// the days, then arrows, Home / End, Page Up / Down (Shift: a year) and Enter.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint
import "DateUtils.js" as DateUtils

T.Control {
    id: control

    // The selected date (a JS Date) or null.
    property var value: null
    // The month shown first (default: the value's, else today's).
    property var initialMonth: null
    // Selectable range; Blueprint's defaults are 20 years back to 6 months ahead.
    property var minDate: DateUtils.defaultMinDate()
    property var maxDate: DateUtils.defaultMaxDate()
    property bool canClearSelection: true
    // Outline today's date.
    property bool highlightCurrentDay
    // Today and Clear buttons under the month.
    property bool showActionsBar
    property string todayButtonText: qsTr("Today")
    property string clearButtonText: qsTr("Clear")
    // true for Blueprint's list, or an array of { label, date, includeTime }.
    property var shortcuts: false
    property int selectedShortcutIndex: -1
    property bool reverseMonthAndYearMenus
    // react-day-picker's showWeekNumber.
    property bool showWeekNumbers
    // "" (no time), "minute", "second" or "millisecond".
    property string timePrecision: ""
    // Time picker options.
    property bool useAmPm
    property bool showArrowButtons

    // The month on display.
    property int displayYear: __initial.getFullYear()
    property int displayMonth: __initial.getMonth()

    // A new value; isUserChange is false when it moved with the month shown.
    signal changed(var date, bool isUserChange)
    signal shortcutChanged(var shortcut, int index)

    readonly property bool dark: Blueprint.dark
    readonly property var __initial: DateUtils.initialMonth(initialMonth, value, minDate, maxDate)
    // An array set from C++ or createObject() arrives as an array-like list.
    readonly property bool __hasShortcuts: shortcuts === true || (!!shortcuts && shortcuts.length > 0)
    readonly property var __shortcutList: {
        if (shortcuts === true)
            return DateUtils.defaultShortcuts(true, timePrecision.length > 0, true)
        if (!shortcuts || !(shortcuts.length > 0))
            return []
        return Array.from(shortcuts).map(s => ({ label: s.label, dateRange: [s.date, null], includeTime: s.includeTime }))
    }
    property bool __updating

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 4
    font.pixelSize: Tokens.fontSize

    // Shows the month of a value set from outside.
    onValueChanged: {
        if (!__updating && DateUtils.isValid(value))
            showMonth(value.getFullYear(), value.getMonth(), false)
    }

    // Shows (year, month), keeping it within minDate / maxDate. With moveValue
    // (the menus and buttons), a selected date moves along, like Blueprint.
    function showMonth(year: int, month: int, moveValue: bool) {
        const day = DateUtils.isValid(value) ? value.getDate() : 1
        let date = new Date(year, month, Math.min(day, DateUtils.daysInMonth(year, month)), 12)
        date = DateUtils.clampDay(DateUtils.getDateTime(date, DateUtils.isValid(value) ? value : null), minDate, maxDate)
        displayYear = date.getFullYear()
        displayMonth = date.getMonth()
        if (moveValue && DateUtils.isValid(value) && !DateUtils.isSameDay(date, value))
            __setValue(date, false)
    }

    // Selects `day` like a click on it.
    function selectDay(day: var) {
        if (!DateUtils.isDayInRange(day, minDate, maxDate))
            return
        const next = canClearSelection && DateUtils.isSameDay(day, value) ? null
                   : DateUtils.getDateTime(day, DateUtils.isValid(value) ? value : null)
        if (day.getFullYear() !== displayYear || day.getMonth() !== displayMonth) {
            displayYear = day.getFullYear()
            displayMonth = day.getMonth()
        }
        __setValue(next, true)
    }

    function __setValue(date: var, isUserChange: bool) {
        __updating = true
        value = date
        __updating = false
        changed(date, isUserChange)
    }

    function __today() {
        const today = new Date()
        displayYear = today.getFullYear()
        displayMonth = today.getMonth()
        __setValue(today, true)
    }

    function __pickShortcut(index: int) {
        const shortcut = __shortcutList[index]
        const date = shortcut.dateRange[0]
        if (!DateUtils.isValid(date))
            return
        displayYear = date.getFullYear()
        displayMonth = date.getMonth()
        selectedShortcutIndex = index
        __setValue(shortcut.includeTime ? date : DateUtils.getDateTime(date, DateUtils.isValid(value) ? value : null), true)
        shortcutChanged({ label: shortcut.label, date: date, includeTime: shortcut.includeTime === true }, index)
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
            id: shortcutMenu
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
            spacing: 4

            DateMonthView {
                id: monthView
                objectName: "monthView"
                x: (content.width - width) / 2
                year: control.displayYear
                month: control.displayMonth
                locale: control.locale
                minDate: control.minDate
                maxDate: control.maxDate
                font: control.font
                mirrored: control.mirrored
                value: control.value
                highlightCurrentDay: control.highlightCurrentDay
                showWeekNumbers: control.showWeekNumbers
                reverseMonthAndYearMenus: control.reverseMonthAndYearMenus
                onDayClicked: date => control.selectDay(date)
                onMonthRequested: (year, month) => control.showMonth(year, month, true)
                onFocusMoved: date => {
                    if (date.getFullYear() !== control.displayYear || date.getMonth() !== control.displayMonth) {
                        control.displayYear = date.getFullYear()
                        control.displayMonth = date.getMonth()
                    }
                }
            }

            // The time picker, 4px above and below its box.
            Item {
                visible: control.timePrecision.length > 0
                x: (content.width - width) / 2
                width: timePicker.width
                height: timePicker.height + (control.showArrowButtons ? 0 : 8)

                TimePicker {
                    id: timePicker
                    y: control.showArrowButtons ? 0 : 4
                    precision: control.timePrecision.length > 0 ? control.timePrecision : "minute"
                    useAmPm: control.useAmPm
                    showArrowButtons: control.showArrowButtons
                    value: control.value
                    // minDate / maxDate limit the time on their own days.
                    minTime: DateUtils.isSameDay(control.value, control.minDate) ? control.minDate : null
                    maxTime: DateUtils.isSameDay(control.value, control.maxDate) ? control.maxDate : null
                    onChanged: time => control.__setValue(DateUtils.getDateTime(DateUtils.isValid(control.value)
                                                                               ? control.value : new Date(), time), true)
                }
            }

            Rectangle {
                visible: control.showActionsBar
                x: 4
                width: content.width - 8
                height: 1
                color: Tokens.of(control.dark).divider
            }

            Item {
                visible: control.showActionsBar
                width: content.width
                height: todayButton.height

                Button {
                    id: todayButton
                    x: control.mirrored ? parent.width - width : 0
                    text: control.todayButtonText
                    Blueprint.variant: Blueprint.Minimal
                    enabled: DateUtils.isDayInRange(new Date(), control.minDate, control.maxDate)
                    onClicked: control.__today()
                }
                Button {
                    x: control.mirrored ? 0 : parent.width - width
                    text: control.clearButtonText
                    Blueprint.variant: Blueprint.Minimal
                    enabled: control.canClearSelection
                    onClicked: control.__setValue(null, true)
                }
            }
        }
    }
}
