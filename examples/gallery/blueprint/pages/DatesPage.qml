// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint
import Facet.Gallery

GalleryPage {
    id: page
    title: "Dates"
    description: "DatePicker, DateRangePicker, TimePicker, DateInput and DateRangeInput from "
               + "@blueprintjs/datetime, and Qt's MonthGrid, DayOfWeekRow and WeekNumberColumn drawn like "
               + "Blueprint's calendar. Values are JS Dates; the Qt locale sets month names and the first "
               + "day of the week."

    readonly property var day: new Date(2026, 11, 10, 14, 35)
    readonly property var range: [new Date(2026, 11, 8), new Date(2026, 11, 17)]
    readonly property color muted: Tokens.of(page.Blueprint.dark).textMuted

    function describe(date: var): string {
        if (!date)
            return "No date"
        if (isNaN(date.getTime()))
            return "Invalid date"
        return date.toLocaleString(Qt.locale(), "ddd d MMM yyyy, HH:mm")
    }

    // A placeholder that keeps a pinned popover open while it is scrolled into
    // view (popovers are placed when they open, so wait for the layout first).
    component Stage: Item {
        id: stage
        property bool laidOut: false
        readonly property bool inView: {
            if (!laidOut)
                return false
            const scrolled = page.contentY >= 0
            const p = mapToItem(page, 0, 0)
            return scrolled && p.y > -20 && p.y + height < page.height + 20
        }
        Timer {
            interval: 50
            running: true
            onTriggered: stage.laidOut = true
        }
    }

    component Caption: Label {
        color: page.muted
        font.pixelSize: Tokens.fontSizeSmall
    }

    Example {
        title: "DatePicker"
        description: "Month and year menus, Today / Clear actions (showActionsBar), today outlined "
                   + "(highlightCurrentDay), shortcuts, and a time picker (timePrecision). Like Blueprint, "
                   + "showing another month moves the selected day along."

        ColumnLayout {
            spacing: 8
            DatePicker { id: basicPicker; value: page.day }
            Caption { text: page.describe(basicPicker.value) }
        }
        DatePicker { value: page.day; showActionsBar: true; highlightCurrentDay: true }
        DatePicker { value: page.day; shortcuts: true }
        ColumnLayout {
            spacing: 8
            DatePicker { id: timedPicker; value: page.day; timePrecision: "minute"; useAmPm: true; showArrowButtons: true }
            Caption { text: page.describe(timedPicker.value) }
        }
        DatePicker {
            value: page.day
            minDate: new Date(2026, 11, 5)
            maxDate: new Date(2027, 1, 20)
            showWeekNumbers: true
            reverseMonthAndYearMenus: true
        }
    }

    Example {
        title: "DateRangePicker"
        description: "Two months with range shortcuts and a preview of the range under the mouse; "
                   + "singleMonthOnly, and a TimePicker per boundary with timePrecision."

        ColumnLayout {
            spacing: 8
            DateRangePicker { id: rangePicker; value: page.range; highlightCurrentDay: true }
            Caption {
                text: page.describe(rangePicker.value[0]) + "  →  " + page.describe(rangePicker.value[1])
            }
        }
        DateRangePicker { value: page.range; shortcuts: false; singleMonthOnly: true }
        DateRangePicker { value: page.range; shortcuts: false; timePrecision: "minute"; allowSingleDayRange: true }
    }

    Example {
        title: "DateInput"
        description: "A text input with a DatePicker popover. Type a date in the format (the default "
                   + "placeholder) or pick one; bad text turns the input red on blur."

        ColumnLayout {
            spacing: 12
            DateInput { id: dateInput; value: page.day }
            Caption { text: page.describe(dateInput.value) }
            DateInput { placeholderText: "dd.MM.yyyy"; format: "dd.MM.yyyy"; leftIcon: "calendar" }
            DateInput { value: page.day; timePrecision: "minute"; showActionsBar: true }
            DateInput { value: new Date(NaN) }
            DateInput { value: new Date(2040, 0, 1) }
        }
        ColumnLayout {
            spacing: 12
            DateInput { value: page.day; Blueprint.size: Blueprint.Small }
            DateInput { value: page.day }
            DateInput { value: page.day; Blueprint.size: Blueprint.Large }
            DateInput { value: page.day; enabled: false }
            DateInput { value: page.day; shortcuts: true; highlightCurrentDay: true }
        }
        // Pinned open: the popover is centered under the input, so center the
        // input in a stage as wide as the popover.
        Stage {
            id: inputStage
            width: 250
            height: 300
            DateInput {
                id: pinnedInput
                anchors.horizontalCenter: parent.horizontalCenter
                value: page.day
                popup.closePolicy: Popup.NoAutoClose
                Connections {
                    target: inputStage
                    function onInViewChanged() {
                        if (inputStage.inView)
                            pinnedInput.popup.open()
                        else
                            pinnedInput.popup.close()
                    }
                }
            }
        }
    }

    Example {
        title: "DateRangeInput"
        description: "Start and end inputs sharing a DateRangePicker: picking the start moves on to the "
                   + "end, and a complete range closes the popover."

        DateRangeInput { value: page.range }
        DateRangeInput { allowSingleDayRange: true; shortcuts: false }
    }

    Example {
        title: "TimePicker"
        description: "precision minute, second or millisecond; arrow buttons; AM / PM; minTime / maxTime "
                   + "(9:00-17:30 here). Up / Down step the focused field."

        GridLayout {
            columns: 2
            columnSpacing: 16
            rowSpacing: 12
            Caption { text: "minute" }
            TimePicker { value: page.day }
            Caption { text: "second" }
            TimePicker { value: page.day; precision: "second" }
            Caption { text: "millisecond" }
            TimePicker { value: page.day; precision: "millisecond" }
            Caption { text: "disabled" }
            TimePicker { value: page.day; enabled: false }
        }
        GridLayout {
            columns: 2
            columnSpacing: 16
            rowSpacing: 12
            Caption { text: "arrows" }
            TimePicker { value: page.day; precision: "second"; showArrowButtons: true }
            Caption { text: "AM / PM" }
            TimePicker { value: page.day; useAmPm: true; showArrowButtons: true }
            Caption { text: "9:00-17:30" }
            TimePicker {
                value: page.day
                minTime: new Date(0, 0, 0, 9, 0)
                maxTime: new Date(0, 0, 0, 17, 30)
            }
        }
    }

    Example {
        title: "Qt calendar controls"
        description: "MonthGrid, DayOfWeekRow and WeekNumberColumn (ISO weeks, six rows, today outlined) "
                   + "with the Blueprint look; MonthGrid emits clicked(date)."

        Repeater {
            model: [Qt.locale("en_US"), Qt.locale("de_DE")]
            delegate: GridLayout {
                id: calendar
                required property var modelData
                columns: 2
                columnSpacing: 0
                rowSpacing: 0

                Item { implicitWidth: 1; implicitHeight: 1 }
                DayOfWeekRow { locale: grid.locale }
                WeekNumberColumn { month: grid.month; year: grid.year; locale: grid.locale }
                MonthGrid {
                    id: grid
                    month: Calendar.December
                    year: 2026
                    locale: calendar.modelData
                }
            }
        }
    }
}
