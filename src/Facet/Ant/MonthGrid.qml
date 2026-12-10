// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Qt's MonthGrid drawn as the day grid of antd's date panel
// (date-picker/style/panel.js): cellWidth (36px) columns, a cellHeight
// (24px) box per day with borderRadiusSM, today outlined in colorPrimary,
// cellHoverBg on hover and the days of the other months in
// colorTextDisabled.
//
//     ColumnLayout {
//         DayOfWeekRow { locale: grid.locale; Layout.fillWidth: true }
//         MonthGrid {
//             id: grid
//             month: Calendar.December
//             year: 2026
//             selectedDate: picked
//             onClicked: date => picked = date
//             Layout.fillWidth: true
//         }
//     }
//
// Facet.Ant additions (they work with `import QtQuick.Controls`; `import
// Facet.Ant` also makes them known to qmllint):
//   selectedDate            a Date drawn selected (colorPrimary)
//   rangeStart, rangeEnd    a range drawn with antd's range band
//   disabledDate            function(date) returning true for dates drawn
//                           disabled (clicked() is still emitted for them)
// For the full antd picker (header, month and year panels, input) use
// DatePicker; for a big calendar, CalendarView.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.AbstractMonthGrid {
    id: control

    property var selectedDate: null
    property var rangeStart: null
    property var rangeEnd: null
    property var disabledDate: null

    readonly property AntToken __t: Ant.token
    readonly property DateMath __m: DateMath {
        locale: control.locale
    }
    readonly property real __cellWidth: __t.controlHeightSM * 1.5
    // cellHeight plus pickerCellPaddingVertical above and below.
    readonly property real __rowHeight: __t.controlHeightSM + 2 * (__t.paddingXXS + __t.paddingXXS / 2)

    // Not derived from the content: the cells follow the control's size.
    implicitWidth: Math.max(implicitBackgroundWidth, 7 * __cellWidth + 6 * spacing + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight, 6 * __rowHeight + 5 * spacing + topPadding + bottomPadding)

    spacing: 0
    font.pixelSize: __t.fontSize

    delegate: DateCell {
        id: cell
        required property var model
        readonly property var date: new Date(model.year, model.month, model.day)

        width: (control.availableWidth - 6 * control.spacing) / 7
        height: (control.availableHeight - 5 * control.spacing) / 6
        token: control.__t
        mirrored: control.mirrored
        text: model.day
        inView: model.month === control.month
        today: model.today
        selected: control.__m.same(date, control.selectedDate, "date")
        disabled: typeof control.disabledDate === "function" && control.disabledDate(date)
        hovered: hover.hovered
        rangeStart: control.__m.isDate(control.rangeEnd) && control.__m.same(date, control.rangeStart, "date")
        rangeEnd: control.__m.isDate(control.rangeStart) && control.__m.same(date, control.rangeEnd, "date")
        inRange: control.__m.between(date, control.rangeStart, control.rangeEnd, "date")
                 && !rangeStart && !rangeEnd

        HoverHandler {
            id: hover
            cursorShape: cell.disabled ? Qt.ForbiddenCursor : Qt.PointingHandCursor
        }
    }

    contentItem: Grid {
        rows: 6
        columns: 7
        rowSpacing: control.spacing
        columnSpacing: control.spacing
        layoutDirection: control.mirrored ? Qt.RightToLeft : Qt.LeftToRight

        Repeater {
            model: control.source
            delegate: control.delegate
        }
    }
}
