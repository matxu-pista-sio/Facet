// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One month of the Blueprint date pickers (spec section 38), laid out like
// react-day-picker inside Blueprint's DatePicker: a caption with month and
// year menus and previous / next buttons over a 1px line, the weekday header,
// and 4 to 6 weeks of 30px days. The picker owns the state; this view draws
// it and reports clicks, hovers, month changes and keyboard moves.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint
import "DateUtils.js" as DateUtils

Item {
    id: root

    required property int year
    required property int month          // 0-11
    property var locale: Qt.locale()
    property var minDate: null
    property var maxDate: null
    property font font

    // Selection: `value` in single mode, `range` ([start, end]) in range mode,
    // plus the hover preview of the next range.
    property bool rangeMode
    property var value: null
    property var range: [null, null]
    property var hoverRange: null

    property bool highlightCurrentDay
    property bool hideOutsideDays
    property bool showWeekNumbers
    property bool reverseMonthAndYearMenus
    // Right-to-left layout (the picker's `mirrored`).
    property bool mirrored
    // "both" (DatePicker), "previous" or "next" (the two months of a range
    // picker), or "none".
    property string navigation: "both"
    // Month limits of the previous / next buttons (inclusive, as y * 12 + m).
    property int firstMonth: minDate ? DateUtils.monthIndex(minDate.getFullYear(), minDate.getMonth()) : -1e6
    property int lastMonth: maxDate ? DateUtils.monthIndex(maxDate.getFullYear(), maxDate.getMonth()) : 1e6

    // The day with the keyboard focus, shown while the grid has active focus.
    property var focusDate: null
    readonly property bool gridFocused: table.activeFocus

    signal dayClicked(var date)
    signal dayEntered(var date)
    signal dayExited(var date)
    // A new month from the menus or the previous / next buttons.
    signal monthRequested(int year, int month)
    // The keyboard focus moved to `date`, which may be in another month.
    signal focusMoved(var date)

    readonly property bool dark: Blueprint.dark
    readonly property ThemeTokens __t: Tokens.of(dark)
    readonly property int __current: DateUtils.monthIndex(year, month)
    readonly property int __firstDayOfWeek: locale.firstDayOfWeek
    readonly property var __weeks: DateUtils.monthWeeks(year, month, __firstDayOfWeek)
    readonly property var __today: new Date()
    readonly property int __cell: 30
    readonly property real __tableWidth: (showWeekNumbers ? 8 : 7) * __cell
    // react-day-picker: the month is at least 210px wide (240 with week numbers).
    readonly property real __monthWidth: Math.max(__tableWidth, caption.implicitWidth)

    // Positioners (the weekday header, the weeks, the menus) follow `mirrored`
    // exactly once, whether it comes from LayoutMirroring or not.
    LayoutMirroring.enabled: mirrored
    LayoutMirroring.childrenInherit: true

    // Each month has a 4px margin on both sides, like .bp6-datepicker .rdp-month.
    implicitWidth: __monthWidth + 8
    implicitHeight: caption.height + 5 + header.height + weeks.height

    // Gives the day grid the keyboard focus (after the caption in Tab order).
    function focusGrid() {
        table.forceActiveFocus(Qt.TabFocusReason)
    }

    function moveFocus(date) {
        // Stay within minDate / maxDate, like react-day-picker.
        const d = DateUtils.clampDay(date, minDate, maxDate)
        focusDate = DateUtils.startOfDay(d)
        focusMoved(focusDate)
    }

    // --- Caption ------------------------------------------------------------

    component CaptionSelect: ComboBox {
        id: select

        // Put the caret right after the text (the month menu) instead of at
        // the right edge (the year menu).
        property bool hugText
        property bool rtl
        readonly property font __boldFont: Qt.font({ family: select.font.family, pixelSize: select.font.pixelSize,
                                                     weight: Font.DemiBold })
        readonly property real __widestText: {
            let w = 0
            const items = select.model || []
            for (let i = 0; i < items.length; ++i)
                w = Math.max(w, metrics.advanceWidth(items[i].text))
            // A native select is a little wider than its widest option.
            return Math.ceil(w) + 4
        }

        Blueprint.variant: Blueprint.Minimal
        leftPadding: rtl ? 16 : 4
        rightPadding: rtl ? 4 : 16
        textRole: "text"
        valueRole: "value"
        implicitContentWidthPolicy: T.ComboBox.ContentItemImplicitWidth

        FontMetrics {
            id: metrics
            font: select.__boldFont
        }

        // Bold text, as wide as the widest option (like a native select).
        contentItem: Item {
            implicitWidth: select.__widestText
            implicitHeight: label.implicitHeight

            Text {
                id: label
                anchors.fill: parent
                text: select.displayText
                font: select.__boldFont
                color: select.__colors.text
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
            }
        }

        indicator: Icon {
            readonly property real textEnd: select.leftPadding + metrics.advanceWidth(select.displayText) + 2
            x: {
                const atEnd = select.width - width - 2
                const pos = select.hugText ? Math.min(atEnd, textEnd) : atEnd
                return select.rtl ? select.width - width - pos : pos
            }
            y: (select.height - height) / 2
            name: "double-caret-vertical"
            color: select.enabled ? Tokens.of(select.Blueprint.dark).icon : Tokens.of(select.Blueprint.dark).textDisabled
        }
    }

    component NavButton: Button {
        Blueprint.variant: Blueprint.Minimal
        display: T.AbstractButton.IconOnly
        focusPolicy: Qt.TabFocus
        // react-day-picker hides (but keeps the room of) a button that cannot move.
        opacity: enabled ? 1 : 0
    }

    readonly property var __monthOptions: {
        const minYear = minDate ? minDate.getFullYear() : -1e6
        const maxYear = maxDate ? maxDate.getFullYear() : 1e6
        const start = year === minYear ? minDate.getMonth() : 0
        const end = year === maxYear ? maxDate.getMonth() : 11
        const options = []
        for (let m = start; m <= end; ++m)
            options.push({ text: locale.standaloneMonthName(m, Locale.LongFormat), value: m })
        return options
    }
    readonly property var __yearOptions: {
        const minYear = minDate ? minDate.getFullYear() : year - 20
        const maxYear = maxDate ? maxDate.getFullYear() : year + 20
        const options = []
        for (let y = minYear; y <= maxYear; ++y)
            options.push({ text: String(y), value: y })
        // Blueprint keeps an out-of-range display year in the list.
        if (year > maxYear)
            options.push({ text: String(year), value: year })
        return options
    }

    Item {
        id: caption

        x: 4
        width: root.__monthWidth
        height: 30
        // Two buttons (or a button and its spacer) and the two menus.
        implicitWidth: 60 + monthSelect.implicitWidth + yearSelect.implicitWidth

        Row {
            id: selects
            // Mirrored along with the view (LayoutMirroring below).
            layoutDirection: root.reverseMonthAndYearMenus ? Qt.RightToLeft : Qt.LeftToRight
            x: {
                if (root.navigation === "both") {
                    // Menus at the start, buttons at the end.
                    return root.mirrored ? caption.width - width : 0
                }
                // Range months: menus centered between the button and its spacer.
                return 30 + (caption.width - 60 - width) / 2
            }

            CaptionSelect {
                id: monthSelect
                objectName: "monthSelect"
                hugText: true
                rtl: root.mirrored
                model: root.__monthOptions
                currentIndex: root.__monthOptions.findIndex(o => o.value === root.month)
                onActivated: index => root.monthRequested(root.year, root.__monthOptions[index].value)
                Accessible.name: qsTr("Month")
            }
            CaptionSelect {
                id: yearSelect
                objectName: "yearSelect"
                rtl: root.mirrored
                model: root.__yearOptions
                currentIndex: root.__yearOptions.findIndex(o => o.value === root.year)
                onActivated: index => {
                    // Keep the month, within minDate / maxDate.
                    const y = root.__yearOptions[index].value
                    const m = Math.max(root.firstMonth, Math.min(root.lastMonth, DateUtils.monthIndex(y, root.month)))
                    root.monthRequested(Math.floor(m / 12), m % 12)
                }
                Accessible.name: qsTr("Year")
            }
        }

        NavButton {
            id: previousButton
            objectName: "previousButton"
            visible: root.navigation === "both" || root.navigation === "previous"
            x: {
                const start = root.navigation === "both" ? caption.width - 60 : 0
                return root.mirrored ? caption.width - width - start : start
            }
            icon.name: root.mirrored ? "chevron-right" : "chevron-left"
            enabled: root.__current > root.firstMonth
            onClicked: root.monthRequested(Math.floor((root.__current - 1) / 12), (root.__current - 1) % 12)
            Accessible.name: qsTr("Go to the previous month")
        }
        NavButton {
            id: nextButton
            objectName: "nextButton"
            visible: root.navigation === "both" || root.navigation === "next"
            x: {
                const start = caption.width - 30
                return root.mirrored ? caption.width - width - start : start
            }
            icon.name: root.mirrored ? "chevron-left" : "chevron-right"
            enabled: root.__current < root.lastMonth
            onClicked: root.monthRequested(Math.floor((root.__current + 1) / 12), (root.__current + 1) % 12)
            Accessible.name: qsTr("Go to the next month")
        }
    }

    // padding-bottom 4 and a 1px line under the caption (no dark override in Blueprint).
    Rectangle {
        x: 4
        y: caption.height + 4
        width: root.__monthWidth
        height: 1
        color: Tokens.alpha(Colors.black, 0.15)
    }

    // --- Table --------------------------------------------------------------

    // The weekday header and the weeks. It takes the keyboard focus after the
    // caption, on the selected day, else today, else the first day of the
    // month, and moves it with the arrow keys (react-day-picker's roving focus).
    Item {
        id: table

        x: 4 + (root.__monthWidth - root.__tableWidth) / 2
        y: caption.height + 5
        width: root.__tableWidth
        height: header.height + weeks.height
        activeFocusOnTab: true

        Row {
            id: header


            Item {
                visible: root.showWeekNumbers
                width: root.__cell
                height: root.__cell
            }
            Repeater {
                model: 7
                delegate: Text {
                    required property int index
                    readonly property int day: (root.__firstDayOfWeek + index) % 7
                    width: root.__cell
                    height: root.__cell
                    topPadding: 4
                    text: DateUtils.weekdayLabel(root.locale.dayName(day, Locale.ShortFormat))
                    font.family: root.font.family
                    font.pixelSize: root.font.pixelSize
                    font.weight: Font.DemiBold
                    color: root.__t.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    Accessible.name: root.locale.dayName(day, Locale.LongFormat)
                }
            }
        }

        Column {
            id: weeks

            y: header.height

            Repeater {
                model: root.__weeks
                delegate: Row {
                    id: week
                    required property var modelData

                    Text {
                        visible: root.showWeekNumbers
                        width: root.__cell
                        height: root.__cell
                        text: DateUtils.weekNumber(week.modelData[0].date, root.__firstDayOfWeek,
                                                   root.__firstDayOfWeek === 1 ? 4 : 1)
                        font.family: root.font.family
                        font.pixelSize: 11
                        // Blueprint keeps gray1 in the dark theme too.
                        color: Colors.gray1
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Repeater {
                        model: week.modelData
                        delegate: Item {
                            id: cell

                            required property var modelData
                            readonly property var date: modelData.date
                            readonly property bool outside: modelData.outside
                            readonly property bool disabledDay: !DateUtils.isDayInRange(date, root.minDate, root.maxDate)
                            readonly property bool hidden: root.hideOutsideDays && outside

                            // "day:2026-12-10", for tests and UI automation.
                            objectName: "day:" + date.getFullYear() + "-" + (date.getMonth() + 1) + "-" + date.getDate()
                            width: root.__cell
                            height: root.__cell

                            DateDay {
                                anchors.fill: parent
                                visible: !cell.hidden
                                text: cell.date.getDate()
                                font: root.font
                                dark: root.dark
                                outside: cell.outside
                                disabledDay: cell.disabledDay
                                selected: root.rangeMode
                                          ? DateUtils.isSameDay(cell.date, root.range[0]) || DateUtils.isSameDay(cell.date, root.range[1])
                                          : DateUtils.isSameDay(cell.date, root.value)
                                today: DateUtils.isSameDay(cell.date, root.__today)
                                highlightToday: root.highlightCurrentDay
                                hovered: mouse.containsMouse && !cell.disabledDay
                                pressed: mouse.pressed && !cell.disabledDay
                                focusVisible: table.activeFocus && DateUtils.isSameDay(cell.date, root.focusDate)

                                rangeMode: root.rangeMode
                                rangeStart: root.rangeMode && DateUtils.isSameDay(cell.date, root.range[0])
                                rangeEnd: root.rangeMode && DateUtils.isSameDay(cell.date, root.range[1])
                                rangeMiddle: root.rangeMode && DateUtils.isDayBetween(cell.date, root.range[0], root.range[1], true)
                                hoverRange: root.rangeMode && root.hoverRange !== null
                                            && (DateUtils.isValid(root.range[0]) || DateUtils.isValid(root.range[1]))
                                            && DateUtils.isDayBetween(cell.date, root.hoverRange[0], root.hoverRange[1], false)
                                hoverStart: root.rangeMode && root.hoverRange !== null && DateUtils.isSameDay(cell.date, root.hoverRange[0])
                                hoverEnd: root.rangeMode && root.hoverRange !== null && DateUtils.isSameDay(cell.date, root.hoverRange[1])

                                Accessible.role: Accessible.Button
                                Accessible.name: cell.date.toLocaleDateString(root.locale, Locale.LongFormat)
                                Accessible.selectable: true
                                Accessible.selected: selected
                            }

                            MouseArea {
                                id: mouse
                                anchors.fill: parent
                                enabled: !cell.hidden
                                hoverEnabled: true
                                cursorShape: cell.disabledDay ? Qt.ForbiddenCursor : Qt.PointingHandCursor
                                onClicked: {
                                    if (cell.disabledDay)
                                        return
                                    root.focusDate = DateUtils.startOfDay(cell.date)
                                    root.dayClicked(DateUtils.startOfDay(cell.date))
                                }
                                onContainsMouseChanged: {
                                    if (cell.disabledDay)
                                        return
                                    if (containsMouse)
                                        root.dayEntered(DateUtils.startOfDay(cell.date))
                                    else
                                        root.dayExited(DateUtils.startOfDay(cell.date))
                                }
                            }
                        }
                    }
                }
            }
        }

        onActiveFocusChanged: {
            const firstOfMonth = new Date(root.year, root.month, 1)
            if (!activeFocus || (root.focusDate && DateUtils.isSameMonth(root.focusDate, firstOfMonth)))
                return
            const selected = root.rangeMode ? (root.range[0] || root.range[1]) : root.value
            if (DateUtils.isValid(selected) && DateUtils.isSameMonth(selected, firstOfMonth))
                root.focusDate = DateUtils.startOfDay(selected)
            else if (DateUtils.isSameMonth(root.__today, firstOfMonth))
                root.focusDate = DateUtils.startOfDay(root.__today)
            else
                root.focusDate = DateUtils.startOfDay(DateUtils.clampDay(firstOfMonth, root.minDate, root.maxDate))
        }

        Keys.onPressed: event => {
            const current = root.focusDate || new Date(root.year, root.month, 1)
            const forward = root.mirrored ? -1 : 1
            const lead = (current.getDay() - root.__firstDayOfWeek + 7) % 7
            let next = null
            switch (event.key) {
            case Qt.Key_Left: next = DateUtils.addDays(current, -forward); break
            case Qt.Key_Right: next = DateUtils.addDays(current, forward); break
            case Qt.Key_Up: next = DateUtils.addDays(current, -7); break
            case Qt.Key_Down: next = DateUtils.addDays(current, 7); break
            case Qt.Key_PageUp:
                next = DateUtils.addMonths(current, event.modifiers & Qt.ShiftModifier ? -12 : -1); break
            case Qt.Key_PageDown:
                next = DateUtils.addMonths(current, event.modifiers & Qt.ShiftModifier ? 12 : 1); break
            case Qt.Key_Home: next = DateUtils.addDays(current, -lead); break
            case Qt.Key_End: next = DateUtils.addDays(current, 6 - lead); break
            case Qt.Key_Return:
            case Qt.Key_Enter:
            case Qt.Key_Space:
                if (DateUtils.isDayInRange(current, root.minDate, root.maxDate))
                    root.dayClicked(DateUtils.startOfDay(current))
                event.accepted = true
                return
            default:
                return
            }
            event.accepted = true
            root.moveFocus(next)
        }
    }
}
