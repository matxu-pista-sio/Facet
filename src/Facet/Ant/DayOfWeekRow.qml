// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Qt's DayOfWeekRow drawn as the weekday header of antd's date panel:
// two-letter names ("Su", "Mo", ...) in colorText, one per cellWidth (36px)
// column, 36px high. Give it the MonthGrid's width (and locale) to line the
// columns up.
//
//     DayOfWeekRow { locale: grid.locale; Layout.fillWidth: true }
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.AbstractDayOfWeekRow {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property real __cellWidth: __t.controlHeightSM * 1.5
    readonly property real __rowHeight: __t.controlHeightSM + 2 * (__t.paddingXXS + __t.paddingXXS / 2)

    implicitWidth: Math.max(implicitBackgroundWidth, 7 * __cellWidth + 6 * spacing + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight, __rowHeight + topPadding + bottomPadding)

    spacing: 0
    font.pixelSize: __t.fontSize

    delegate: Text {
        required property string shortName

        width: (control.availableWidth - 6 * control.spacing) / 7
        height: control.availableHeight
        // dayjs' weekdaysMin: the short name without its dot, two letters.
        text: shortName.replace(/\.$/, "").slice(0, 2)
        font: control.font
        color: control.__t.colorText
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    contentItem: Row {
        spacing: control.spacing
        layoutDirection: control.mirrored ? Qt.RightToLeft : Qt.LeftToRight

        Repeater {
            model: control.source
            delegate: control.delegate
        }
    }
}
