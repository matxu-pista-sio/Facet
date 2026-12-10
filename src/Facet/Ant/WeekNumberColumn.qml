// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Qt's WeekNumberColumn drawn like the week numbers of antd's week panel:
// colorTextDisabled numbers in cellHeight boxes, one per MonthGrid row.
// Give it the MonthGrid's height (and month, year, locale) to line the
// rows up.
//
//     WeekNumberColumn {
//         month: grid.month
//         year: grid.year
//         locale: grid.locale
//         Layout.fillHeight: true
//     }
//
// The numbers are Qt's (ISO 8601 weeks).
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.AbstractWeekNumberColumn {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property real __cellWidth: __t.controlHeightSM * 1.5
    readonly property real __rowHeight: __t.controlHeightSM + 2 * (__t.paddingXXS + __t.paddingXXS / 2)

    implicitWidth: Math.max(implicitBackgroundWidth, __cellWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight, 6 * __rowHeight + 5 * spacing + topPadding + bottomPadding)

    spacing: 0
    font.pixelSize: __t.fontSize

    delegate: Text {
        required property int weekNumber

        width: control.availableWidth
        height: (control.availableHeight - 5 * control.spacing) / 6
        text: weekNumber
        font: control.font
        color: control.__t.colorTextDisabled
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    contentItem: Column {
        spacing: control.spacing

        Repeater {
            model: control.source
            delegate: control.delegate
        }
    }
}
