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
    description: "antd DatePicker, RangePicker, TimePicker and Calendar."

    AntExample {
        title: "MonthGrid, DayOfWeekRow and WeekNumberColumn"
        description: "Qt's calendar controls drawn as antd's date panel. selectedDate, rangeStart, rangeEnd and "
                   + "disabledDate are Facet.Ant additions."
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
                month: Calendar.December
                year: 2026
                selectedDate: new Date(2026, 11, 15)
                disabledDate: date => date.getDay() === 0
                onClicked: date => selectedDate = date
            }
        }
        ColumnLayout {
            DayOfWeekRow { locale: rangeGrid.locale; Layout.fillWidth: true }
            MonthGrid {
                id: rangeGrid
                month: Calendar.December
                year: 2026
                rangeStart: new Date(2026, 11, 8)
                rangeEnd: new Date(2026, 11, 15)
            }
        }
    }
}
