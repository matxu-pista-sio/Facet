// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One day cell of the Blueprint date pickers (spec section 38): a 30px minimal
// button with radius 4. The containing view sets the state flags; this item
// only draws them.
import QtQuick
import Facet.Blueprint

Item {
    id: root

    property string text
    property font font
    property bool dark

    property bool outside          // a day of the previous / next month
    property bool disabledDay      // outside minDate / maxDate
    property bool selected
    property bool today
    property bool highlightToday   // Blueprint's highlightCurrentDay border
    property bool hovered
    property bool pressed
    property bool focusVisible

    // Range pickers (DateRangePicker): the selected range and the hover preview.
    property bool rangeMode
    property bool rangeStart
    property bool rangeEnd
    property bool rangeMiddle
    property bool hoverRange
    property bool hoverStart
    property bool hoverEnd

    readonly property ThemeTokens __t: Tokens.of(dark)
    readonly property bool __interactive: !disabledDay
    readonly property bool __hoverRangeOnly: rangeMode && hoverRange && !selected

    implicitWidth: 30
    implicitHeight: 30

    // Range ends square their inner corners, so the range reads as one band.
    readonly property bool __squareLeft: rangeMode && ((rangeEnd && !rangeStart && !hoverStart)
                                                       || (rangeMiddle && !selected)
                                                       || (__hoverRangeOnly)
                                                       || (hoverEnd && !hoverStart && !rangeStart))
    readonly property bool __squareRight: rangeMode && ((rangeStart && !rangeEnd && !hoverEnd)
                                                        || (rangeMiddle && !selected)
                                                        || (__hoverRangeOnly)
                                                        || (hoverStart && !hoverEnd && !rangeEnd))

    readonly property color __background: {
        if (selected) {
            if (pressed)
                return Colors.blue1
            return hovered ? Colors.blue2 : Colors.blue3
        }
        if (rangeMode && rangeMiddle)
            return Tokens.alpha(Colors.blue3, (dark ? 0.2 : 0.1) * (hovered ? 2 : 1))
        if (rangeMode && hoverRange)
            return Tokens.alpha(Colors.blue3, dark ? 0.2 : 0.1)
        if (!__interactive)
            return "transparent"
        if (pressed)
            return Tokens.alpha(Colors.gray3, 0.3)
        if (hovered || focusVisible)
            return Tokens.alpha(Colors.gray3, 0.15)
        return "transparent"
    }

    readonly property color __textColor: {
        if (selected)
            return Colors.white
        if (!__interactive || outside)
            return dark ? Tokens.alpha(Colors.gray4, 0.6) : Tokens.alpha(Colors.gray1, 0.6)
        if (rangeMode && (rangeMiddle || hoverRange))
            return dark ? Colors.lightGray5 : Colors.blue2
        return dark ? Colors.white : Colors.darkGray1
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: root.__squareLeft ? 0 : Tokens.radius
        bottomLeftRadius: root.__squareLeft ? 0 : Tokens.radius
        topRightRadius: root.__squareRight ? 0 : Tokens.radius
        bottomRightRadius: root.__squareRight ? 0 : Tokens.radius
        color: root.__background
        // highlightCurrentDay: a 1px border around today.
        border.width: root.today && root.highlightToday ? 1 : 0
        border.color: root.dark ? Tokens.alpha(Colors.white, 0.2) : Tokens.alpha(Colors.black, 0.15)
    }

    Text {
        anchors.fill: parent
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.text
        font: root.font
        color: root.__textColor
        // react-day-picker fades days of other months to half opacity.
        opacity: root.outside && !root.selected ? 0.5 : 1
    }

    FocusRing {
        visible: root.focusVisible
        targetRadius: Tokens.radius
        border.color: root.selected ? Colors.blue3 : root.__t.focus
    }
}
