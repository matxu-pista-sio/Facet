// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// DayOfWeekRow drawn like the weekday header of Blueprint's DatePicker (spec
// section 38): 30px cells, 4px top padding, 14px semi-bold two-letter names
// ("Su", "Mo", ...) in the locale's week order.
//
//     DayOfWeekRow { locale: Qt.locale("de_DE") }
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint
import "DateUtils.js" as DateUtils

T.AbstractDayOfWeekRow {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentItem.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentItem.implicitHeight + topPadding + bottomPadding)

    spacing: 0
    font.pixelSize: Tokens.fontSize
    font.weight: Font.DemiBold

    delegate: Text {
        required property string shortName
        required property string longName
        required property int index

        // The control sizes every cell; place them in a row.
        x: control.mirrored ? (6 - index) * (width + control.spacing) : index * (width + control.spacing)
        topPadding: 4
        text: DateUtils.weekdayLabel(shortName)
        font: control.font
        color: control.enabled ? Tokens.of(control.Blueprint.dark).text : Tokens.of(control.Blueprint.dark).textDisabled
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        Accessible.name: longName
    }

    // The control sizes the cells to fill the content item (seven columns), so
    // the implicit size must not come from the cells.
    contentItem: Item {
        implicitWidth: 7 * 30 + 6 * control.spacing
        implicitHeight: 30

        Repeater {
            model: control.source
            delegate: control.delegate
        }
    }
}
