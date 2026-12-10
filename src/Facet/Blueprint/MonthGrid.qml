// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// MonthGrid drawn like the day grid of Blueprint's DatePicker (spec section
// 38): 30px days with radius 4, a hover / pressed fill, days of the other
// months faded, and today outlined (Blueprint's highlightCurrentDay). Like
// every MonthGrid it shows six weeks and stretches its cells to its size.
//
//     DayOfWeekRow { locale: grid.locale }
//     MonthGrid {
//         id: grid
//         month: Calendar.December
//         year: 2026
//         onClicked: date => console.log(date)
//     }
//
// MonthGrid has no selection of its own; DatePicker is the full picker.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint
import "DateUtils.js" as DateUtils

T.AbstractMonthGrid {
    id: control

    // The day under a press, for the pressed fill.
    property var __pressedDate: null

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentItem.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentItem.implicitHeight + topPadding + bottomPadding)

    spacing: 0
    font.pixelSize: Tokens.fontSize

    onPressed: date => __pressedDate = date
    onReleased: __pressedDate = null
    onPressAndHold: __pressedDate = null

    delegate: DateDay {
        id: cell

        required property var model
        required property int index

        // The control sizes every cell; place them in rows of seven.
        x: {
            const column = index % 7
            const step = width + control.spacing
            return control.mirrored ? (6 - column) * step : column * step
        }
        y: Math.floor(index / 7) * (height + control.spacing)
        text: model.day
        font: control.font
        dark: control.Blueprint.dark
        outside: model.month !== control.month
        disabledDay: !control.enabled
        today: model.today
        highlightToday: true
        hovered: hover.hovered && control.enabled
        pressed: DateUtils.isSameDay(control.__pressedDate, model.date)

        Accessible.role: Accessible.Button
        Accessible.name: model.date.toLocaleDateString(control.locale, Locale.LongFormat)

        HoverHandler {
            id: hover
        }
    }

    // T.AbstractMonthGrid sizes the cells to fill the content item (six rows of
    // seven) and finds them among its children, so this is a plain item whose
    // implicit size does not come from the cells.
    contentItem: Item {
        implicitWidth: 7 * 30 + 6 * control.spacing
        implicitHeight: 6 * 30 + 5 * control.spacing

        Repeater {
            model: control.source
            delegate: control.delegate
        }
    }
}
