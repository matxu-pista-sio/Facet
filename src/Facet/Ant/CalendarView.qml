// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Calendar. It is called CalendarView because QtQuick.Controls
// already has a `Calendar` (the month enumeration, Calendar.January, ...).
//
//     CalendarView { onSelected: date => console.log(date) }
//     CalendarView {
//         cellRender: date => date.getDate() === 8 ? "Team meeting" : ""
//     }
//     CalendarView {
//         cellDelegate: Component {                  // anything in the cells
//             Tag {
//                 required property var date
//                 visible: date.getDay() === 1
//                 text: "Standup"
//             }
//         }
//     }
//     CalendarView { fullscreen: false; width: 300 } // antd's card calendar
//     CalendarView { mode: "year" }                  // months instead of days
//
// The header picks the year and the month (two Selects) and the mode
// (Month / Year), like antd. Fullscreen cells are 116px high with the date
// at the top end, a 2px colorSplit line on top (colorPrimary for today),
// controlItemBgHover on hover and controlItemBgActive for the selected
// date; cellDelegate (a Component with a `required property var date`) or
// cellRender(date) (a string) fills the area under the date. With
// fullscreen: false it is the small date panel. `value` is the selected
// Date: selected(date) fires on clicks, changed(date) when value changes,
// panelChanged(date, mode) when the month or the mode on show changes.
// validRange [start, end] and disabledDate(date) disable dates.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Control {
    id: control

    property var value: new Date()
    // "month" (days) or "year" (months).
    property string mode: "month"
    property bool fullscreen: true
    property bool showHeader: true
    // [start, end] Dates outside which nothing can be picked.
    property var validRange: null
    property var disabledDate: null
    property Component cellDelegate: null
    property var cellRender: null

    signal selected(var date)
    signal changed(var date)
    signal panelChanged(var date, string mode)

    // The month (year) on show.
    property var viewDate: __m.isDate(value) ? value : new Date()

    readonly property AntToken __t: Ant.token
    readonly property DateMath __m: DateMath {
        locale: control.locale
    }
    property var __today: new Date()
    readonly property bool __hasRange: Array.isArray(validRange) && __m.isDate(validRange[0]) && __m.isDate(validRange[1])
    readonly property int __firstYear: __hasRange ? validRange[0].getFullYear() : viewDate.getFullYear() - 10
    readonly property int __lastYear: __hasRange ? validRange[1].getFullYear() : viewDate.getFullYear() + 9
    // antd's date content: three lines of fontHeightSM + marginXS, plus 2 lineWidths.
    readonly property real __contentHeight: (__t.fontHeightSM + __t.marginXS) * 3 + 2 * __t.lineWidth
    readonly property real __cellHeight: __t.controlHeightSM + __contentHeight + __t.paddingXS / 2 + __t.lineWidthBold

    function __isDisabled(d: var): bool {
        if (__hasRange && (__m.compare(d, validRange[0], "date") < 0 || __m.compare(d, validRange[1], "date") > 0))
            return true
        return typeof disabledDate === "function" && !!disabledDate(d)
    }
    function __isDisabledUnit(d: var, unit: string): bool {
        return __isDisabled(__m.startOf(d, unit)) && __isDisabled(__m.endOf(d, unit))
    }
    function __select(picked: var) {
        // A month picked in year mode keeps the selected day (clamped).
        let d = picked
        if (mode === "year" && __m.isDate(value))
            d = new Date(picked.getFullYear(), picked.getMonth(),
                         Math.min(value.getDate(), __m.daysInMonth(picked.getFullYear(), picked.getMonth())))
        if (mode === "year" ? __isDisabledUnit(d, "month") : __isDisabled(d))
            return
        const differs = !__m.same(d, value, "date")
        const otherPanel = !__m.same(d, viewDate, mode === "year" ? "year" : "month")
        value = d
        viewDate = d
        if (otherPanel)
            panelChanged(d, mode)
        selected(d)
        if (differs)
            changed(d)
    }
    function __show(d: var, nextMode: string) {
        viewDate = d
        mode = nextMode
        panelChanged(d, nextMode)
    }

    implicitWidth: fullscreen ? 7 * 160 : 300
    implicitHeight: (showHeader ? header.implicitHeight : 0) + body.implicitHeight
    font.pixelSize: __t.fontSize
    Accessible.role: Accessible.Table

    background: Rectangle {
        color: control.__t.colorBgContainer
        radius: control.fullscreen ? 0 : control.__t.borderRadiusLG
    }

    // ---- Header: year, month and mode --------------------------------------------

    Item {
        id: header
        visible: control.showHeader
        width: control.width
        implicitHeight: (control.fullscreen ? control.__t.controlHeight : control.__t.controlHeightSM) + 2 * control.__t.paddingSM

        Row {
            id: headerRow
            readonly property real inset: control.fullscreen ? 0 : control.__t.paddingXS
            x: control.mirrored ? inset : parent.width - width - inset
            anchors.verticalCenter: parent.verticalCenter
            spacing: control.__t.marginXS
            layoutDirection: control.mirrored ? Qt.RightToLeft : Qt.LeftToRight
            Ant.size: control.fullscreen ? Ant.Middle : Ant.Small

            ComboBox {
                readonly property var years: {
                    const out = []
                    for (let y = control.__firstYear; y <= control.__lastYear; ++y)
                        out.push(String(y))
                    return out
                }
                width: Math.max(80, implicitWidth)
                implicitWidth: implicitContentWidth + leftPadding + rightPadding
                model: years
                currentIndex: control.viewDate.getFullYear() - control.__firstYear
                Accessible.name: qsTr("Year")
                onActivated: index => {
                    const y = control.__firstYear + index
                    control.__show(new Date(y, control.viewDate.getMonth(), 1), control.mode)
                }
            }
            ComboBox {
                visible: control.mode === "month"
                width: Math.max(70, implicitWidth)
                implicitWidth: implicitContentWidth + leftPadding + rightPadding
                model: {
                    const out = []
                    for (let m = 0; m < 12; ++m)
                        out.push(control.locale.monthName(m, Locale.ShortFormat))
                    return out
                }
                currentIndex: control.viewDate.getMonth()
                Accessible.name: qsTr("Month")
                onActivated: index => control.__show(new Date(control.viewDate.getFullYear(), index, 1), control.mode)
            }
            RadioGroup {
                model: [qsTr("Month"), qsTr("Year")]
                optionType: "button"
                currentIndex: control.mode === "year" ? 1 : 0
                onActivated: index => control.__show(control.viewDate, index === 1 ? "year" : "month")
            }
        }
    }

    // ---- Body --------------------------------------------------------------------------

    Item {
        id: body
        y: control.showHeader ? header.height : 0
        width: control.width
        height: control.height - y
        implicitHeight: control.fullscreen ? full.implicitHeight : card.implicitHeight + card.y

        // Card: antd's date (or month) panel under a colorSplit line.
        Rectangle {
            visible: !control.fullscreen
            width: parent.width
            height: control.__t.lineWidth
            color: control.__t.colorSplit
        }
        DatePanel {
            id: card
            visible: !control.fullscreen
            y: control.__t.lineWidth
            width: parent.width
            height: implicitHeight
            token: control.__t
            math: control.__m
            picker: control.mode === "year" ? "month" : "date"
            mode: picker
            viewDate: control.viewDate
            selected: control.value
            today: control.__today
            disabledDate: d => control.__isDisabled(d)
            mirrored: control.mirrored
            showHeader: false
            bodyPaddingVertical: control.__t.paddingXS
            bodyPaddingHorizontal: 0
            contentHeight: 256
            weekdayHeight: control.__t.controlHeightSM * 0.75
            padDays: true
            onPicked: date => control.__select(date)
        }

        // Fullscreen: big cells with content.
        Item {
            id: full
            visible: control.fullscreen
            width: parent.width
            readonly property bool months: control.mode === "year"
            readonly property int columns: months ? 3 : 7
            readonly property int rows: months ? 4 : 6
            readonly property real weekHeight: months ? 0 : control.__t.controlHeightSM * 0.75 + control.__t.paddingXXS
            readonly property var gridStart: control.__m.weekStart(new Date(control.viewDate.getFullYear(), control.viewDate.getMonth(), 1))
            implicitHeight: 2 * control.__t.paddingXS + weekHeight + rows * control.__cellHeight

            function columnX(col: int): real {
                const w = width / columns
                return control.mirrored ? width - (col + 1) * w : col * w
            }
            function dateAt(index: int): var {
                return months ? new Date(control.viewDate.getFullYear(), index, 1)
                              : new Date(gridStart.getFullYear(), gridStart.getMonth(), gridStart.getDate() + index)
            }

            Repeater {
                model: full.months ? 0 : 7

                Text {
                    required property int index
                    readonly property int day: (control.__m.firstDayOfWeek() + index) % 7
                    x: full.columnX(index)
                    y: control.__t.paddingXS
                    width: full.width / 7
                    height: control.__t.controlHeightSM * 0.75
                    text: String(control.locale.dayName(day, Locale.ShortFormat)).replace(/\.$/, "").slice(0, 2)
                    font.pixelSize: control.__t.fontSize
                    color: control.__t.colorText
                    horizontalAlignment: control.mirrored ? Text.AlignLeft : Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                    // th padding-inline-end: paddingSM.
                    leftPadding: control.mirrored ? control.__t.paddingSM : 0
                    rightPadding: control.mirrored ? 0 : control.__t.paddingSM
                }
            }

            Repeater {
                model: full.columns * full.rows

                Item {
                    id: cell
                    required property int index
                    readonly property var date: full.dateAt(index)
                    readonly property string unit: full.months ? "month" : "date"
                    readonly property bool inView: full.months || date.getMonth() === control.viewDate.getMonth()
                    readonly property bool today: control.__m.same(date, control.__today, unit)
                    readonly property bool isSelected: inView && control.__m.same(date, control.value, unit)
                    readonly property bool disabled: full.months ? control.__isDisabledUnit(date, "month") : control.__isDisabled(date)

                    x: full.columnX(index % full.columns)
                    y: control.__t.paddingXS + full.weekHeight + Math.floor(index / full.columns) * control.__cellHeight
                    width: full.width / full.columns
                    height: control.__cellHeight

                    // antd's calendar-date: marginXS / 2 apart, a lineWidthBold line on top.
                    Rectangle {
                        id: dateBox
                        anchors.fill: parent
                        anchors.leftMargin: control.__t.marginXS / 2
                        anchors.rightMargin: control.__t.marginXS / 2
                        color: cell.isSelected ? control.__t.controlItemBgActive
                             : area.containsMouse && !cell.disabled ? control.__t.controlItemBgHover
                             : cell.disabled ? control.__t.colorBgContainerDisabled : "transparent"

                        Behavior on color {
                            ColorAnimation { duration: control.__t.motionDurationSlow }
                        }

                        Rectangle {
                            width: parent.width
                            height: control.__t.lineWidthBold
                            color: cell.today ? control.__t.colorPrimary : control.__t.colorSplit
                        }

                        Text {
                            x: control.__t.paddingXS
                            y: control.__t.lineWidthBold + control.__t.paddingXS / 2
                            width: parent.width - 2 * control.__t.paddingXS
                            height: control.__t.controlHeightSM
                            text: full.months ? control.locale.monthName(cell.date.getMonth(), Locale.ShortFormat)
                                              : (cell.date.getDate() < 10 ? "0" : "") + cell.date.getDate()
                            font.pixelSize: control.__t.fontSize
                            horizontalAlignment: control.mirrored ? Text.AlignLeft : Text.AlignRight
                            verticalAlignment: Text.AlignVCenter
                            color: cell.isSelected ? control.__t.colorPrimary
                                 : !cell.inView || cell.disabled ? control.__t.colorTextDisabled : control.__t.colorText

                            Behavior on color {
                                ColorAnimation { duration: control.__t.motionDurationSlow }
                            }
                        }

                        // The content area: cellRender's text or a cellDelegate.
                        Item {
                            id: content
                            x: control.__t.paddingXS
                            y: control.__t.lineWidthBold + control.__t.paddingXS / 2 + control.__t.controlHeightSM
                            width: parent.width - 2 * control.__t.paddingXS
                            height: control.__contentHeight
                            clip: true

                            property Item item: null
                            function rebuild() {
                                if (item)
                                    item.destroy()
                                item = control.cellDelegate ? control.cellDelegate.createObject(content, { date: cell.date }) : null
                            }
                            Component.onCompleted: rebuild()
                            Connections {
                                target: control
                                function onCellDelegateChanged() {
                                    content.rebuild()
                                }
                            }
                            // `date` is a required property: recreate on change.
                            Connections {
                                target: cell
                                function onDateChanged() {
                                    content.rebuild()
                                }
                            }

                            Text {
                                visible: typeof control.cellRender === "function"
                                width: parent.width
                                text: visible ? String(control.cellRender(cell.date) || "") : ""
                                wrapMode: Text.Wrap
                                font.pixelSize: control.__t.fontSize
                                color: control.__t.colorText
                                horizontalAlignment: control.mirrored ? Text.AlignRight : Text.AlignLeft
                            }
                        }
                    }

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: cell.disabled ? Qt.ForbiddenCursor : Qt.PointingHandCursor
                        onClicked: control.__select(cell.date)
                    }
                }
            }
        }
    }
}
