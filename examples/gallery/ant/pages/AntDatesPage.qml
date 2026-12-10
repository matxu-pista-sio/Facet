// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Dates"
    description: "antd DatePicker, RangePicker, TimePicker and Calendar (CalendarView¹), and Qt's MonthGrid, "
               + "DayOfWeekRow and WeekNumberColumn drawn like antd's date panel. Values are JS Dates; formats are "
               + "Qt date formats. ¹ QtQuick.Controls already has a Calendar type."

    readonly property var today: {
        const d = new Date()
        return new Date(d.getFullYear(), d.getMonth(), d.getDate())
    }
    function daysFromToday(n) {
        return new Date(today.getFullYear(), today.getMonth(), today.getDate() + n)
    }

    AntExample {
        title: "Basic"
        description: "Click a picker to open its panel. The header's month and year switch to the month, year and "
                   + "decade panels; typing a date and pressing Enter takes it; the arrow keys move the active "
                   + "cell. TimePicker changes wait for OK."
        Item {
            implicitWidth: 300
            implicitHeight: 400
            DatePicker {
                value: page.daysFromToday(5)
                Component.onCompleted: open = true
            }
        }
        Item {
            implicitWidth: 180
            implicitHeight: 320
            TimePicker {
                value: new Date(2026, 11, 10, 12, 8, 23)
                Component.onCompleted: open = true
            }
        }
        ColumnLayout {
            spacing: 12
            DatePicker {
                onChanged: (date, text) => basicLabel.text = "changed: " + (text || "(cleared)")
            }
            RangePicker { }
            TimePicker { }
            DatePicker { showTime: true }
            Label {
                id: basicLabel
                text: "changed: -"
                color: page.Ant.token.colorTextDescription
            }
        }
    }

    AntExample {
        title: "RangePicker"
        description: "Pick the start, then the end; the band follows the pointer until the end is picked, and an end "
                     + "before the start swaps them. The arrow points at the input being filled."
        ColumnLayout {
            spacing: 12
            RangePicker { value: [page.daysFromToday(-2), page.daysFromToday(5)] }
            RangePicker { picker: "week" }
            RangePicker { picker: "month" }
            RangePicker { picker: "quarter" }
            RangePicker { picker: "year" }
        }
    }

    AntExample {
        title: "Sizes, variants and status"
        description: "Ant.size: Large, Middle and Small; Ant.variant: Outlined, Filled, Borderless and Underlined; "
                   + "Ant.status: Error and Warning; enabled: false."
        ColumnLayout {
            spacing: 12
            DatePicker { value: page.today; Ant.size: Ant.Large }
            DatePicker { value: page.today }
            DatePicker { value: page.today; Ant.size: Ant.Small }
            DatePicker { value: page.today; enabled: false }
        }
        ColumnLayout {
            spacing: 12
            DatePicker { placeholderText: "Outlined" }
            DatePicker { placeholderText: "Filled"; Ant.variant: Ant.Filled }
            DatePicker { placeholderText: "Borderless"; Ant.variant: Ant.Borderless }
            DatePicker { placeholderText: "Underlined"; Ant.variant: Ant.Underlined }
        }
        ColumnLayout {
            spacing: 12
            DatePicker { Ant.status: Ant.Error }
            DatePicker { Ant.status: Ant.Warning }
            TimePicker { Ant.status: Ant.Error }
            RangePicker { Ant.status: Ant.Warning }
        }
        ColumnLayout {
            spacing: 12
            RangePicker { value: [page.today, page.daysFromToday(7)]; Ant.size: Ant.Large }
            RangePicker { value: [page.today, page.daysFromToday(7)] }
            RangePicker { value: [page.today, page.daysFromToday(7)]; Ant.size: Ant.Small }
            RangePicker { Ant.variant: Ant.Filled }
        }
    }

    AntExample {
        title: "Picker modes and formats"
        description: "picker: \"week\", \"month\", \"quarter\" or \"year\". format takes a Qt date format; antd's defaults "
                   + "are yyyy-MM-dd, gggg-wo (week-based year and week), yyyy-MM, yyyy-'Q'q and yyyy."
        ColumnLayout {
            spacing: 12
            DatePicker { picker: "week"; value: page.today }
            DatePicker { picker: "month"; value: page.today }
            DatePicker { picker: "quarter"; value: page.today }
            DatePicker { picker: "year"; value: page.today }
        }
        ColumnLayout {
            spacing: 12
            DatePicker { format: "dd/MM/yyyy"; value: page.today }
            DatePicker { format: "ddd d MMM yyyy"; value: page.today }
            DatePicker { picker: "week"; locale: Qt.locale("de_DE"); value: page.today }
            DatePicker { picker: "month"; format: "MMMM yyyy"; value: page.today }
        }
    }

    AntExample {
        title: "Date and time"
        description: "showTime adds the time columns and OK (antd's needConfirm). TimePicker: use12Hours, a shorter "
                   + "format, steps and disabled hours."
        ColumnLayout {
            spacing: 12
            DatePicker { showTime: true; value: new Date(2026, 11, 10, 9, 41, 5) }
            DatePicker { showTime: true; format: "yyyy-MM-dd HH:mm" }
        }
        ColumnLayout {
            spacing: 12
            TimePicker { value: new Date(2026, 11, 10, 12, 8, 23) }
            TimePicker { use12Hours: true; value: new Date(2026, 11, 10, 13, 8, 23) }
            TimePicker { format: "HH:mm"; value: new Date(2026, 11, 10, 12, 8) }
        }
        ColumnLayout {
            spacing: 12
            TimePicker { hourStep: 2; minuteStep: 15; secondStep: 10 }
            TimePicker {
                placeholderText: "Working hours"
                disabledHours: () => [0, 1, 2, 3, 4, 5, 6, 7, 19, 20, 21, 22, 23]
            }
        }
    }

    AntExample {
        title: "Disabled dates and presets"
        description: "disabledDate(date) and minDate / maxDate keep dates from being picked; presets list shortcuts "
                   + "beside the panel and preview them on hover."
        ColumnLayout {
            spacing: 12
            DatePicker {
                placeholderText: "No weekends"
                disabledDate: date => date.getDay() === 0 || date.getDay() === 6
            }
            DatePicker {
                placeholderText: "Next 30 days"
                minDate: page.today
                maxDate: page.daysFromToday(30)
            }
        }
        ColumnLayout {
            spacing: 12
            DatePicker {
                placeholderText: "With presets"
                presets: [
                    { label: "Yesterday", value: page.daysFromToday(-1) },
                    { label: "Last Week", value: page.daysFromToday(-7) },
                    { label: "Last Month", value: () => {
                        const d = new Date()
                        return new Date(d.getFullYear(), d.getMonth() - 1, d.getDate())
                    } }
                ]
            }
            RangePicker {
                presets: [
                    { label: "Last 7 Days", value: [page.daysFromToday(-7), page.today] },
                    { label: "Last 14 Days", value: [page.daysFromToday(-14), page.today] },
                    { label: "Last 30 Days", value: [page.daysFromToday(-30), page.today] }
                ]
            }
        }
    }

    AntExample {
        title: "CalendarView (antd Calendar)"
        description: "fullscreen: false is antd's card calendar; mode: \"year\" shows months. In fullscreen cells, "
                   + "cellRender(date) returns a text and cellDelegate is a Component with a `date` property."
        Rectangle {
            implicitWidth: 302
            implicitHeight: card.implicitHeight + 2
            color: "transparent"
            radius: page.Ant.token.borderRadiusLG
            border.color: page.Ant.token.colorBorderSecondary
            CalendarView {
                id: card
                x: 1
                y: 1
                width: 300
                fullscreen: false
            }
        }
        Rectangle {
            implicitWidth: 302
            implicitHeight: yearCard.implicitHeight + 2
            color: "transparent"
            radius: page.Ant.token.borderRadiusLG
            border.color: page.Ant.token.colorBorderSecondary
            CalendarView {
                id: yearCard
                x: 1
                y: 1
                width: 300
                fullscreen: false
                mode: "year"
            }
        }
        CalendarView {
            width: Math.max(600, page.width - 112)
            cellRender: date => date.getDate() === 8 ? "Team meeting" : date.getDate() === 21 ? "Release" : ""
            cellDelegate: Component {
                Tag {
                    required property var date
                    visible: date.getDay() === 1
                    text: "Standup"
                    color: "blue"
                }
            }
        }
    }

    AntExample {
        title: "MonthGrid, DayOfWeekRow and WeekNumberColumn"
        description: "Qt's calendar controls drawn as antd's date panel. selectedDate, rangeStart, rangeEnd and "
                   + "disabledDate are Facet.Ant additions; the week numbers are Qt's (ISO 8601)."
        GridLayout {
            columns: 2
            columnSpacing: 0
            rowSpacing: 0
            Item { implicitWidth: 1; implicitHeight: 1 }
            DayOfWeekRow {
                locale: grid.locale
                Layout.fillWidth: true
            }
            WeekNumberColumn {
                month: grid.month
                year: grid.year
                locale: grid.locale
                Layout.fillHeight: true
            }
            MonthGrid {
                id: grid
                month: page.today.getMonth()
                year: page.today.getFullYear()
                selectedDate: page.daysFromToday(5)
                disabledDate: date => date.getDay() === 0
                onClicked: date => selectedDate = date
            }
        }
        ColumnLayout {
            DayOfWeekRow { locale: rangeGrid.locale; Layout.fillWidth: true }
            MonthGrid {
                id: rangeGrid
                month: page.today.getMonth()
                year: page.today.getFullYear()
                rangeStart: page.daysFromToday(-2)
                rangeEnd: page.daysFromToday(5)
            }
        }
    }
}
