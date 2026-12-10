// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// WeekNumberColumn drawn like the week numbers of Blueprint's DatePicker
// (spec section 38): 30px cells, 0.75em (11px) gray1 numbers, one per week
// row of MonthGrid.
//
//     RowLayout {
//         WeekNumberColumn { month: grid.month; year: grid.year; locale: grid.locale }
//         MonthGrid { id: grid }
//     }
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.AbstractWeekNumberColumn {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentItem.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentItem.implicitHeight + topPadding + bottomPadding)

    spacing: 0
    font.pixelSize: 11

    delegate: Text {
        required property int weekNumber
        required property int index

        // The control sizes every cell; stack them.
        y: index * (height + control.spacing)
        text: weekNumber
        font: control.font
        // Blueprint keeps gray1 in the dark theme too.
        color: control.enabled ? Colors.gray1 : Tokens.of(control.Blueprint.dark).textDisabled
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // The control sizes the cells to fill the content item (six rows), so the
    // implicit size must not come from the cells.
    contentItem: Item {
        implicitWidth: 30
        implicitHeight: 6 * 30 + 5 * control.spacing

        Repeater {
            model: control.source
            delegate: control.delegate
        }
    }
}
