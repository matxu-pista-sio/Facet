// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint DateRangeInput (@blueprintjs/datetime, spec section 38): start
// and end inputs, 2px apart, sharing a DateRangePicker popover.
//
//     DateRangeInput { onChanged: range => console.log(range[0], range[1]) }
//     DateRangeInput { value: [new Date(2026, 11, 8), new Date(2026, 11, 17)]; format: "dd.MM.yyyy" }
//     DateRangeInput { allowSingleDayRange: true; shortcuts: false }
//
// Focusing an input opens the popover and makes the picker change that end
// of the range; after the start is picked the end input takes the focus,
// and a complete range closes the popover (closeOnSelection). While the
// mouse is over a day, the inputs preview the range a click would select.
// Typed dates apply as soon as they parse; bad text shows the danger intent
// and "Invalid date", "Out of range" or "Overlapping dates".
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Facet.Blueprint
import "DateUtils.js" as DateUtils

Item {
    id: control

    // [start, end]: JS Dates or nulls.
    property var value: [null, null]
    // Qt date format of the text (see Date.toLocaleString).
    property string format: DateUtils.defaultFormat(timePrecision)
    // Optional function(date, locale) -> string and function(text, locale) -> Date.
    property var formatDate: null
    property var parseDate: null
    property var minDate: DateUtils.defaultMinDate()
    property var maxDate: DateUtils.defaultMaxDate()
    property bool allowSingleDayRange
    property bool closeOnSelection: true
    property string startPlaceholderText: qsTr("Start date")
    property string endPlaceholderText: qsTr("End date")
    property string invalidDateMessage: qsTr("Invalid date")
    property string outOfRangeMessage: qsTr("Out of range")
    property string overlappingDatesMessage: qsTr("Overlapping dates")
    property var locale: Qt.locale()
    // Stretch in a layout, the two inputs sharing the width (Blueprint's `fill`).
    property bool fill

    // DateRangePicker options.
    property bool contiguousCalendarMonths: true
    property bool singleMonthOnly
    property var shortcuts: true
    property bool highlightCurrentDay
    property string timePrecision: ""

    readonly property alias popup: popover
    readonly property alias picker: rangePicker
    readonly property Item startInput: fields.count > 0 ? fields.itemAt(0) : null
    readonly property Item endInput: fields.count > 1 ? fields.itemAt(1) : null

    signal changed(var range)
    // Text that does not parse, or a date out of range or after the end.
    signal error(var range)

    // The end of the range the picker changes: "start" or "end".
    property string __boundary: "start"
    // The range under the mouse in the picker.
    property var __hover: null

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight
    Layout.fillWidth: fill

    function __format(date: var): string {
        if (!DateUtils.isDate(date))
            return ""
        if (!DateUtils.isValid(date))
            return invalidDateMessage
        if (!DateUtils.isDayInRange(date, minDate, maxDate))
            return outOfRangeMessage
        return formatDate ? formatDate(date, locale) : DateUtils.format(date, format, locale)
    }

    function __parse(input: string): var {
        if (input.length === 0)
            return null
        if (input === invalidDateMessage || input === outOfRangeMessage || input === overlappingDatesMessage)
            return new Date(NaN)
        const parsed = parseDate ? parseDate(input, locale) : DateUtils.parse(input, format, locale)
        return parsed === null || parsed === undefined || parsed === false ? new Date(NaN) : parsed
    }

    // Whether `date` can be end `index` of the range.
    function __acceptable(date: var, index: int): bool {
        if (!DateUtils.isValid(date) || !DateUtils.isDayInRange(date, minDate, maxDate))
            return false
        const other = value[1 - index]
        if (!DateUtils.isValid(other))
            return true
        const order = DateUtils.compareDay(index === 0 ? date : other, index === 0 ? other : date)
        return order < 0 || (order === 0 && allowSingleDayRange)
    }

    function __setEnd(index: int, date: var) {
        const range = [value[0], value[1]]
        range[index] = date
        value = range
    }

    // A new range from the picker: move the focus to the end that is missing,
    // or close when the range is complete.
    function __picked(range: var) {
        if (!popover.opened)
            return
        value = [range[0], range[1]]
        __hover = null
        if (!DateUtils.isValid(range[0]))
            startInput.forceActiveFocus()
        else if (!DateUtils.isValid(range[1]))
            endInput.forceActiveFocus()
        else if (closeOnSelection)
            popover.close()
        __syncTexts(true)
        changed(value)
    }

    // The two ends are both set and the end is before the start.
    function __overlapping(): bool {
        return DateUtils.isValid(value[0]) && DateUtils.isValid(value[1])
               && DateUtils.isDayInRange(value[1], minDate, maxDate) && !__acceptable(value[1], 1)
    }

    // The text of a field that is not being typed in.
    function __displayText(index: int): string {
        return index === 1 && __overlapping() ? overlappingDatesMessage : __format(value[index])
    }

    // Shows the hover preview, else the range; `all` also resets the field
    // being typed in.
    function __syncTexts(all: bool) {
        for (let i = 0; i < 2; ++i) {
            const field = fields.itemAt(i) as InputGroup
            if (!field)
                continue
            if (__hover !== null)
                field.text = __format(__hover[i])
            else if (all || !field.activeFocus)
                field.text = __displayText(i)
        }
    }

    onValueChanged: __syncTexts(false)
    Component.onCompleted: __syncTexts(true)

    Row {
        id: row
        spacing: 2

        Repeater {
            id: fields
            model: 2
            delegate: InputGroup {
                id: field

                required property int index
                readonly property var date: control.value[index]
                readonly property bool bad: DateUtils.isDate(date)
                                            && (!DateUtils.isValid(date) || !DateUtils.isDayInRange(date, control.minDate, control.maxDate)
                                                || (index === 1 && control.__overlapping()))

                width: control.fill ? (control.width - row.spacing) / 2 : implicitWidth
                placeholderText: activeFocus
                                 ? control.__format(index === 0 ? control.minDate : control.maxDate)
                                 : index === 0 ? control.startPlaceholderText : control.endPlaceholderText
                Blueprint.intent: bad && control.__hover === null && !activeFocus ? Blueprint.Danger : Blueprint.NoIntent
                Accessible.name: index === 0 ? control.startPlaceholderText : control.endPlaceholderText

                onActiveFocusChanged: {
                    if (activeFocus) {
                        control.__boundary = index === 0 ? "start" : "end"
                        text = DateUtils.isValid(date) ? control.__format(date) : ""
                        popover.open()
                        return
                    }
                    // Leaving the field: apply or reject what was typed.
                    if (text.length === 0) {
                        if (DateUtils.isDate(date)) {
                            control.__setEnd(index, null)
                            control.changed(control.value)
                        }
                    } else if (text !== control.__displayText(index)) {
                        const parsed = control.__parse(text)
                        const ok = control.__acceptable(parsed, index)
                        control.__setEnd(index, parsed)
                        if (ok)
                            control.changed(control.value)
                        else
                            control.error(control.value)
                    }
                    text = control.__displayText(index)
                }

                onTextEdited: {
                    const parsed = control.__parse(text)
                    if (control.__acceptable(parsed, index)) {
                        control.__setEnd(index, parsed)
                        control.changed(control.value)
                    } else if (text.length === 0) {
                        control.__setEnd(index, null)
                        control.changed(control.value)
                    }
                }

                onPressed: {
                    if (!popover.opened)
                        popover.open()
                }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape && popover.opened) {
                        popover.close()
                        field.focus = false
                        event.accepted = true
                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        // Apply and move on: start -> end -> close.
                        const parsed = control.__parse(text)
                        if (control.__acceptable(parsed, index)) {
                            control.__setEnd(index, parsed)
                            control.changed(control.value)
                            if (index === 0 && !DateUtils.isValid(control.value[1]))
                                control.endInput.forceActiveFocus()
                            else if (control.closeOnSelection && DateUtils.isValid(control.value[0])
                                     && DateUtils.isValid(control.value[1]))
                                popover.close()
                        }
                        event.accepted = true
                    }
                }
            }
        }
    }

    DatePopover {
        id: popover

        DateRangePicker {
            id: rangePicker

            minDate: control.minDate
            maxDate: control.maxDate
            allowSingleDayRange: control.allowSingleDayRange
            contiguousCalendarMonths: control.contiguousCalendarMonths
            singleMonthOnly: control.singleMonthOnly
            shortcuts: control.shortcuts
            highlightCurrentDay: control.highlightCurrentDay
            timePrecision: control.timePrecision
            locale: control.locale
            boundaryToModify: control.__boundary
            onChanged: range => control.__picked(range)
            onHoverChanged: range => {
                control.__hover = range
                control.__syncTexts(true)
            }
        }
    }

    // The picker shows the valid part of the range.
    Binding {
        target: rangePicker
        property: "value"
        value: [DateUtils.isValid(control.value[0]) ? control.value[0] : null,
                DateUtils.isValid(control.value[1]) ? control.value[1] : null]
    }
}
