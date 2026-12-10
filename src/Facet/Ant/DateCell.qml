// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One cell of an antd picker panel (date-picker/style/panel.js,
// genPickerCellInnerStyle): a cellHeight (24px) inner box holding the text,
// over a cellHeight band (the cell's ::before) that spans the whole cell for
// ranges, disabled dates and week rows.
//
//   inner   selected / range ends: colorPrimary + colorTextLightSolid;
//           hover: cellHoverBg; today: a 1px colorPrimary outline
//   band    in range: cellActiveWithRangeBg (half width at the range ends);
//           disabled: cellBgDisabled; week rows: bandColor
//
// Used by the MonthGrid style, the picker panels and CalendarView's card mode.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property string text
    // The cell belongs to the month (year, decade) on show; others are muted.
    property bool inView: true
    property bool today
    property bool selected
    property bool disabled
    property bool hovered
    property bool rangeStart
    property bool rangeEnd
    property bool inRange
    // Width of the inner box: cellHeight for days, pickerYearMonthCellWidth
    // for months, quarters and years; 0 fits the text plus innerPadding.
    property real innerWidth: token.controlHeightSM
    property real innerPadding: 0
    // The band behind the inner box (antd hides it on the decade panel).
    property bool showBand: true
    // Week rows draw their own band: a color and which ends are rounded.
    property color bandColor: "transparent"
    property bool bandRoundStart
    property bool bandRoundEnd
    // Text color override (week rows); transparent keeps the default.
    property color textColor: "transparent"
    property bool mirrored

    readonly property real __h: token.controlHeightSM
    readonly property real __r: token.borderRadiusSM
    readonly property bool __active: inView && !disabled
    readonly property bool __edge: __active && (rangeStart || rangeEnd)
    readonly property bool __primary: __active && (selected || rangeStart || rangeEnd)
    // A range of one cell has no band; a range end has half of one.
    readonly property bool __halfBand: __edge && rangeStart !== rangeEnd
    // The band half points towards the rest of the range.
    readonly property bool __bandOnRight: rangeStart !== mirrored

    implicitWidth: token.controlHeightSM * 1.5
    implicitHeight: token.controlHeightSM + 2 * (token.paddingXXS + token.paddingXXS / 2)

    Rectangle {
        id: band
        readonly property color fill: root.disabled ? root.token.colorBgContainerDisabled
                                    : root.bandColor.a > 0 ? root.bandColor
                                    : root.__active && (root.inRange || root.rangeStart || root.rangeEnd)
                                      ? root.token.controlItemBgActive : "transparent"
        visible: root.showBand && fill.a > 0 && !(root.__edge && root.rangeStart && root.rangeEnd)
        x: root.__halfBand && root.__bandOnRight ? root.width / 2 : 0
        width: root.__halfBand ? root.width / 2 : root.width
        height: root.__h
        anchors.verticalCenter: parent.verticalCenter
        color: fill
        topLeftRadius: (root.mirrored ? root.bandRoundEnd : root.bandRoundStart) ? root.__r : 0
        bottomLeftRadius: topLeftRadius
        topRightRadius: (root.mirrored ? root.bandRoundStart : root.bandRoundEnd) ? root.__r : 0
        bottomRightRadius: topRightRadius

        Behavior on color {
            ColorAnimation { duration: root.token.motionDurationMid }
        }
    }

    Rectangle {
        id: inner
        // A range end keeps only its outer corners rounded.
        readonly property bool squareStart: root.__edge && root.rangeEnd && !root.rangeStart
        readonly property bool squareEnd: root.__edge && root.rangeStart && !root.rangeEnd

        anchors.centerIn: parent
        width: root.innerWidth > 0 ? root.innerWidth : label.implicitWidth + 2 * root.innerPadding
        height: root.__h
        topLeftRadius: (root.mirrored ? squareEnd : squareStart) ? 0 : root.__r
        bottomLeftRadius: topLeftRadius
        topRightRadius: (root.mirrored ? squareStart : squareEnd) ? 0 : root.__r
        bottomRightRadius: topRightRadius
        color: {
            if (root.__primary)
                return root.token.colorPrimary
            if (root.inView && root.disabled && root.selected)
                return root.token.colorFillSecondary
            if (root.hovered && !root.disabled && (!root.inView || !(root.selected || root.rangeStart || root.rangeEnd)))
                return root.token.controlItemBgHover
            return "transparent"
        }

        Behavior on color {
            ColorAnimation { duration: root.token.motionDurationMid }
        }

        // Today: a 1px colorPrimary (disabled: colorTextDisabled) outline.
        Rectangle {
            visible: root.today && root.inView
            anchors.fill: parent
            radius: root.__r
            color: "transparent"
            border.width: root.token.lineWidth
            border.color: root.disabled ? root.token.colorTextDisabled : root.token.colorPrimary
        }

        Text {
            id: label
            anchors.centerIn: parent
            text: root.text
            font.pixelSize: root.token.fontSize
            color: root.textColor.a > 0 ? root.textColor
                 : root.__primary ? root.token.colorTextLightSolid
                 : root.inView && !root.disabled ? root.token.colorText : root.token.colorTextDisabled
        }
    }
}
