// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint DateInput (@blueprintjs/datetime, spec section 38): a text input
// that opens a DatePicker in a popover. Typing a date selects it; picking a
// day fills in the text.
//
//     DateInput { onChanged: date => console.log(date) }
//     DateInput { value: new Date(2026, 11, 10); format: "dd.MM.yyyy" }
//     DateInput { timePrecision: "minute"; showActionsBar: true }
//     DateInput {
//         formatDate: date => date.toLocaleDateString(Qt.locale(), Locale.ShortFormat)
//         parseDate: text => Date.fromLocaleDateString(Qt.locale(), text, Locale.ShortFormat)
//         placeholderText: "Pick a date"
//     }
//
// `value` is a JS Date or null; typed text that does not parse makes it an
// invalid Date, and a date outside minDate / maxDate is out of range: the
// input then shows the danger intent and "Invalid date" / "Out of range".
// `format` is a Qt date format (default "yyyy-MM-dd", with the time for
// timePrecision); it is also the default placeholder. Focus or click opens
// the popover; Tab moves into it, Enter applies the text, Escape closes.
// It is an InputGroup, so leftIcon, rightElement and Blueprint.size work.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Facet.Blueprint
import "DateUtils.js" as DateUtils

InputGroup {
    id: control

    // The date (a JS Date) or null.
    property var value: null
    // Qt date format of the text (see Date.toLocaleString).
    property string format: DateUtils.defaultFormat(timePrecision)
    // Optional function(date, locale) -> string and function(text, locale) -> Date.
    property var formatDate: null
    property var parseDate: null
    property var minDate: DateUtils.defaultMinDate()
    property var maxDate: DateUtils.defaultMaxDate()
    // Close the popover when a day is clicked.
    property bool closeOnSelection: true
    property string invalidDateMessage: qsTr("Invalid date")
    property string outOfRangeMessage: qsTr("Out of range")
    // Stretch in a layout (Blueprint's `fill`).
    property bool fill
    // Month and day names, the first day of the week and the text format.
    property var locale: Qt.locale()

    // DatePicker options.
    property bool canClearSelection: true
    property bool highlightCurrentDay
    property bool showActionsBar
    property var shortcuts: false
    property bool reverseMonthAndYearMenus
    property string timePrecision: ""
    property bool useAmPm

    // The popover with the DatePicker.
    readonly property alias popup: popover
    readonly property alias picker: datePicker

    // A new date (or null); isUserChange is false when the picker moved it
    // along with the month shown.
    signal changed(var date, bool isUserChange)
    // Text that does not parse, or a date out of range, when leaving the input.
    signal error(var date)

    readonly property bool __isError: DateUtils.isDate(value)
                                      && (!DateUtils.isValid(value) || !DateUtils.isDayInRange(value, minDate, maxDate))

    Layout.fillWidth: fill
    placeholderText: formatDate && parseDate ? "" : format
    Blueprint.intent: __isError && (!activeFocus || text === invalidDateMessage || text === outOfRangeMessage)
                      ? Blueprint.Danger : Blueprint.NoIntent

    Accessible.role: Accessible.ComboBox

    function __format(date: var): string {
        if (!DateUtils.isDate(date))
            return ""
        if (!DateUtils.isValid(date))
            return invalidDateMessage
        if (!DateUtils.isDayInRange(date, minDate, maxDate))
            return outOfRangeMessage
        return formatDate ? formatDate(date, locale) : DateUtils.format(date, format, locale)
    }

    // null for empty text, an invalid Date for text that does not parse.
    function __parse(input: string): var {
        if (input.length === 0 || input === invalidDateMessage || input === outOfRangeMessage)
            return input.length === 0 ? null : new Date(NaN)
        const parsed = parseDate ? parseDate(input, locale) : DateUtils.parse(input, format, locale)
        return parsed === null || parsed === undefined || parsed === false ? new Date(NaN) : parsed
    }

    // Blueprint's handleDateChange: a date from the picker or from Enter.
    function __pick(date: var, isUserChange: bool, viaEnter: bool) {
        const previous = value
        if (date === null) {
            value = null
            text = ""
            changed(null, isUserChange)
            return
        }
        const keepOpen = !isUserChange || !closeOnSelection
                         || (DateUtils.isValid(previous)
                             && (DateUtils.hasMonthChanged(previous, date)
                                 || (timePrecision.length > 0 && DateUtils.hasTimeChanged(previous, date))))
        value = date
        text = __format(date)
        if (!keepOpen)
            popover.close()
        changed(date, isUserChange)
    }

    onValueChanged: {
        if (!activeFocus)
            text = __format(value)
    }
    Component.onCompleted: text = __format(value)

    onActiveFocusChanged: {
        if (activeFocus) {
            popover.open()
            return
        }
        // Leaving the input: apply or reject what was typed.
        if (text.length === 0) {
            if (value !== null) {
                value = null
                changed(null, true)
            }
        } else if (text !== __format(value)) {
            const date = __parse(text)
            if (DateUtils.isValid(date) && DateUtils.isDayInRange(date, minDate, maxDate)) {
                value = date
                changed(date, true)
            } else {
                value = date
                error(date)
            }
        }
        text = __format(value)
    }

    onTextEdited: {
        const date = __parse(text)
        if (DateUtils.isValid(date) && DateUtils.isDayInRange(date, minDate, maxDate)) {
            value = date
            changed(date, true)
        } else {
            if (text.length === 0)
                changed(null, true)
            value = date
        }
    }

    onPressed: {
        if (!popover.opened)
            popover.open()
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape && popover.opened) {
            popover.close()
            focus = false
            event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            const date = __parse(text)
            if (DateUtils.isValid(date))
                __pick(date, true, true)
            event.accepted = true
        } else if (event.key === Qt.Key_Tab && popover.opened) {
            // Into the popover, like Blueprint.
            const first = datePicker.nextItemInFocusChain(true)
            if (first)
                first.forceActiveFocus(Qt.TabFocusReason)
            event.accepted = true
        } else if (event.key === Qt.Key_Backtab) {
            popover.close()
        }
    }

    DatePopover {
        id: popover

        DatePicker {
            id: datePicker

            minDate: control.minDate
            maxDate: control.maxDate
            canClearSelection: control.canClearSelection
            highlightCurrentDay: control.highlightCurrentDay
            showActionsBar: control.showActionsBar
            shortcuts: control.shortcuts
            reverseMonthAndYearMenus: control.reverseMonthAndYearMenus
            timePrecision: control.timePrecision
            useAmPm: control.useAmPm
            locale: control.locale
            onChanged: (date, isUserChange) => control.__pick(date, isUserChange, false)
        }
    }

    // The picker shows the input's date (not an invalid one).
    Binding {
        target: datePicker
        property: "value"
        value: control.__isError ? null : control.value
    }
}
