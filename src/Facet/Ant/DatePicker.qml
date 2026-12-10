// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design DatePicker: an input that opens antd's date panel.
//
//     DatePicker { onChanged: (date, text) => console.log(date, text) }
//     DatePicker { value: new Date(2026, 11, 10); Ant.size: Ant.Large }
//     DatePicker { picker: "month" }               // "week", "quarter", "year" too
//     DatePicker { showTime: true }                // date and time, confirmed with OK
//     DatePicker { format: "dd/MM/yyyy" }          // a Qt date format
//     DatePicker { disabledDate: date => date.getDay() === 0 }
//     DatePicker { presets: [ { label: "Yesterday", value: yesterday } ] }
//
// `value` is a JS Date or null. changed(date, dateString) fires when the
// user picks, types or clears a date; typing a date in `format` takes it on
// Enter or when the field loses focus. `open` opens and closes the panel,
// and its change signal is antd's onOpenChange. Keyboard, with the panel
// open: the arrow keys move the active cell, PageUp / PageDown a month (a
// year with Shift), Enter picks, Escape closes. The header's month and year
// buttons switch to the month, year and decade panels, like antd.
//
// `format` is a Qt date format. antd's defaults map to "yyyy-MM-dd"
// (YYYY-MM-DD), with showTime "yyyy-MM-dd HH:mm:ss", "yyyy-MM" (month),
// "yyyy" (year), "gggg-wo" (week, "2026-51st") and "yyyy-'Q'q" (quarter,
// "2026-Q4"); gggg (week-based year), w / ww / wo (week) and q (quarter)
// are Facet additions to Qt's format. Weeks start on the locale's first day
// of the week (ISO 8601 weeks when it is Monday).
//
// Ant.variant, Ant.status and Ant.size work as on TextField. minDate and
// maxDate limit the dates that can be picked, like disabledDate(date).
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

TextField {
    id: control

    property var value: null
    // "date", "week", "month", "quarter" or "year".
    property string picker: "date"
    // A Qt date format; empty uses antd's default for the picker.
    property string format
    property bool showTime
    // Changes wait for OK (antd's needConfirm; on by default with showTime).
    property bool needConfirm: showTime
    property bool allowClear: true
    // The footer's "Today" (or "Now") link.
    property bool showToday: true
    // function(date) returning true for dates that cannot be picked.
    property var disabledDate: null
    property var minDate: null
    property var maxDate: null
    // [{ label, value }]; value is a Date or a function returning one.
    property var presets: []
    // The month shown when opening without a value.
    property var defaultPickerValue: null
    property bool open
    // Month and day names, first day of the week.
    property var locale: Qt.locale()
    property string suffixIcon: "CalendarOutlined"

    signal changed(var date, string dateString)

    readonly property string displayFormat: format.length > 0 ? format
        : picker === "week" ? "gggg-wo"
        : picker === "month" ? "yyyy-MM"
        : picker === "quarter" ? "yyyy-'Q'q"
        : picker === "year" ? "yyyy"
        : showTime ? "yyyy-MM-dd HH:mm:ss" : "yyyy-MM-dd"

    readonly property DateMath __m: DateMath {
        locale: control.locale
    }
    readonly property string __baseMode: picker === "week" ? "week" : picker
    readonly property bool __mirrored: LayoutMirroring.enabled
    property var __pending: null
    property var __active: null
    property var __today: new Date()
    property bool __typing
    property int __hoveredPreset: -1
    // The date previewed in the input while a cell or a preset is hovered.
    readonly property var __preview: {
        if (!popup.visible)
            return null
        if (__hoveredPreset >= 0)
            return __presetValue(__hoveredPreset)
        if (panel.mode === __baseMode && __m.isDate(panel.hoverDate))
            return showTime ? __m.withTime(panel.hoverDate, __draft) : panel.hoverDate
        return null
    }
    // The value on show: the unconfirmed one while confirming.
    readonly property var __draft: needConfirm && open ? __pending : value
    readonly property string __timeFormat: {
        const f = displayFormat.replace(/'[^']*'/g, "")
        const parts = []
        if (/[Hh]/.test(f))
            parts.push(/h/.test(f) ? "hh" : "HH")
        if (/m/.test(f))
            parts.push("mm")
        if (/s/.test(f))
            parts.push("ss")
        return parts.join(":") + (/[aA]/.test(f) ? " AP" : "")
    }

    // ---- Input -----------------------------------------------------------------

    // antd sizes the input like <input size>: the format's length + 2, at
    // least 12 characters.
    // (Qt's AP counts as antd's A; quotes count as antd's brackets.)
    readonly property int __inputSize: Math.max(10, displayFormat.replace(/AP|ap/g, "A").length) + 2
    readonly property real __inputWidth: Math.round(font.pixelSize * (0.5795 * (__inputSize - 1) + 1.914))
    readonly property real __suffixWidth: __t.paddingXS / 2 + __t.fontSize

    implicitWidth: __inputWidth + leftPadding + rightPadding
    leftPadding: __paddingInline + (__mirrored ? __suffixWidth : 0)
    rightPadding: __paddingInline + (__mirrored ? 0 : __suffixWidth)
    placeholderText: picker === "week" ? qsTr("Select week")
                   : picker === "month" ? qsTr("Select month")
                   : picker === "quarter" ? qsTr("Select quarter")
                   : picker === "year" ? qsTr("Select year") : qsTr("Select date")
    // While previewing, the input shows the hovered date in the placeholder color.
    color: __preview !== null ? "transparent" : __colors.text
    placeholderTextColor: __preview !== null ? "transparent" : __t.colorTextPlaceholder
    __colors.focused: activeFocus || popup.visible
    Accessible.role: Accessible.ComboBox

    Text {
        visible: control.__preview !== null
        x: control.leftPadding
        width: control.width - control.leftPadding - control.rightPadding
        anchors.verticalCenter: parent.verticalCenter
        text: control.__m.format(control.__preview, control.displayFormat)
        font: control.font
        color: control.__t.colorTextPlaceholder
        elide: Text.ElideRight
        horizontalAlignment: control.__mirrored ? Text.AlignRight : Text.AlignLeft
    }

    PickerSuffix {
        x: control.__mirrored ? control.__paddingInline : control.width - width - control.__paddingInline
        anchors.verticalCenter: parent.verticalCenter
        token: control.__t
        icon: control.suffixIcon
        clearable: control.allowClear && control.enabled && !control.readOnly && control.text.length > 0
                   && (control.hovered || control.activeFocus)
        onCleared: control.clearValue()
    }

    // ---- Behaviour ---------------------------------------------------------------

    function clearValue() {
        __pending = null
        __setValue(null)
        if (open)
            open = false
    }

    function __sameValue(a: var, b: var): bool {
        if (!__m.isDate(a) || !__m.isDate(b))
            return !__m.isDate(a) && !__m.isDate(b)
        return a.getTime() === b.getTime()
    }
    function __syncText() {
        // Not __draft: a value change handler can run before that binding updates.
        text = __m.format(needConfirm && open ? __pending : value, displayFormat)
        __typing = false
    }
    function __setValue(d: var) {
        const next = __m.isDate(d) ? d : null
        const differs = !__sameValue(next, value)
        value = next
        __syncText()
        if (differs)
            changed(next, __m.format(next, displayFormat))
    }
    function __isDisabled(d: var): bool {
        return panel.isDisabledCell(d, picker === "week" ? "date" : picker)
    }
    function __presetValue(index: int): var {
        const p = presets[index]
        const v = p && typeof p.value === "function" ? p.value() : p ? p.value : null
        return __m.isDate(v) ? v : null
    }
    // Takes a typed date; returns false (and restores the text) when invalid.
    function __commitTyped(): bool {
        if (!__typing)
            return true
        const t = text.trim()
        if (t.length === 0 && allowClear) {
            __pending = null
            __setValue(null)
            return true
        }
        const d = __m.parse(t, displayFormat)
        if (d !== null && !__isDisabled(d)) {
            __setValue(d)
            return true
        }
        __syncText()
        return false
    }
    function __pick(d: var) {
        if (showTime)
            d = __m.withTime(d, __m.isDate(__pending) ? __pending : value)
        if (needConfirm) {
            __pending = d
            __active = null
            __syncText()
            return
        }
        __setValue(d)
        open = false
    }
    function __confirm() {
        if (!__m.isDate(__pending))
            return
        __setValue(__pending)
        open = false
    }

    // Keyboard: the active cell moves by `step` units of the panel's mode.
    function __moveActive(days: int, months: int) {
        const from = __m.isDate(__active) ? __active
                   : __m.isDate(__draft) ? __draft : panel.viewDate
        let d = months !== 0 ? __m.addMonths(from, months) : __m.addDays(from, days)
        __active = d
        // Follow the active cell with the view.
        const unit = panel.mode === "decade" ? "decade" : panel.mode === "year" ? "year"
                   : panel.mode === "date" || panel.mode === "week" ? "month" : "year"
        if (panel.mode === "decade") {
            if (__m.centuryStart(d.getFullYear()) !== __m.centuryStart(panel.viewDate.getFullYear()))
                panel.viewDate = d
        } else if (!__m.same(d, panel.viewDate, unit)) {
            panel.viewDate = d
        }
    }
    function __keyMove(key: int, shift: bool): bool {
        const mode = panel.mode
        const back = __mirrored ? 1 : -1
        // [left/right, up/down, page] in days or months.
        let h, v, page, inMonths
        if (mode === "date" || mode === "week") {
            h = 1; v = 7; page = shift ? 12 : 1; inMonths = false
        } else if (mode === "month") {
            h = 1; v = 3; page = 12; inMonths = true
        } else if (mode === "quarter") {
            h = 3; v = 12; page = 12; inMonths = true
        } else if (mode === "year") {
            h = 12; v = 36; page = 120; inMonths = true
        } else {
            h = 120; v = 360; page = 1200; inMonths = true
        }
        let n = 0
        switch (key) {
        case Qt.Key_Left: n = back * h; break
        case Qt.Key_Right: n = -back * h; break
        case Qt.Key_Up: n = -v; break
        case Qt.Key_Down: n = v; break
        case Qt.Key_PageUp:
            __moveActive(0, -page)
            return true
        case Qt.Key_PageDown:
            __moveActive(0, page)
            return true
        default:
            return false
        }
        if (inMonths)
            __moveActive(0, n)
        else
            __moveActive(n, 0)
        return true
    }

    Keys.onPressed: event => {
        const enter = event.key === Qt.Key_Return || event.key === Qt.Key_Enter
        if (!control.open) {
            if (enter && control.__typing) {
                control.__commitTyped()
                event.accepted = true
            } else if (event.key === Qt.Key_Down || enter) {
                control.open = true
                event.accepted = true
            }
            return
        }
        if (event.key === Qt.Key_Escape) {
            control.open = false
            event.accepted = true
        } else if (enter) {
            if (control.__typing) {
                if (control.__commitTyped())
                    control.open = false
            } else if (control.__m.isDate(control.__active)) {
                const picked = control.__active
                const modeBefore = panel.mode
                panel.pickCell(picked)
                // Climbing down a mode keeps the cursor on the picked unit.
                control.__active = panel.mode !== modeBefore ? picked : null
            } else if (control.needConfirm) {
                control.__confirm()
            } else {
                control.open = false
            }
            event.accepted = true
        } else if (control.__keyMove(event.key, (event.modifiers & Qt.ShiftModifier) !== 0)) {
            event.accepted = true
        }
    }

    onPressed: {
        if (!open)
            open = true
    }
    onTextEdited: {
        __typing = true
        // A valid date moves the panel to it, like antd.
        const d = __m.parse(text, displayFormat)
        if (d !== null && popup.visible)
            panel.viewDate = d
    }
    onActiveFocusChanged: {
        if (!activeFocus) {
            __commitTyped()
            open = false
        }
    }
    onOpenChanged: {
        if (open && !enabled) {
            open = false
        } else if (open && !popup.visible) {
            __today = new Date()
            __pending = __m.copy(value)
            __active = null
            __hoveredPreset = -1
            panel.mode = __baseMode
            panel.viewDate = __m.isDate(value) ? value
                           : __m.isDate(defaultPickerValue) ? defaultPickerValue : __today
            popup.above = __opensAbove()
            popup.open()
        } else if (!open && popup.visible) {
            // Unconfirmed changes are dropped right away.
            __pending = __m.copy(value)
            if (!__typing)
                __syncText()
            popup.close()
        }
    }
    onValueChanged: __syncText()
    onDisplayFormatChanged: __syncText()
    Component.onCompleted: __syncText()

    function __opensAbove(): bool {
        const window = control.Window.window
        if (!window)
            return false
        const top = control.mapToItem(null, 0, 0).y
        const below = window.height - top - control.height
        const needed = popup.implicitHeight + __t.paddingXXS + __t.paddingXS
        return below < needed && top > below
    }

    PickerDropdown {
        id: popup

        x: control.__mirrored ? control.width - width : 0
        y: above ? -height - control.__t.paddingXXS : control.height + control.__t.paddingXXS

        onClosed: {
            control.open = false
            control.__hoveredPreset = -1
            control.__active = null
            // Unconfirmed changes are dropped.
            control.__pending = control.__m.copy(control.value)
            if (!control.__typing)
                control.__syncText()
        }

        contentItem: Row {
            layoutDirection: control.__mirrored ? Qt.RightToLeft : Qt.LeftToRight

            PickerPresets {
                visible: control.presets.length > 0
                height: parent.height
                token: control.__t
                mirrored: control.__mirrored
                presets: control.presets
                onHovered: index => control.__hoveredPreset = index
                onPicked: index => {
                    control.__hoveredPreset = -1
                    control.__setValue(control.__presetValue(index))
                    control.open = false
                }
            }

            Column {
                Row {
                    layoutDirection: control.__mirrored ? Qt.RightToLeft : Qt.LeftToRight

                    DatePanel {
                        id: panel
                        objectName: "panel"
                        token: control.__t
                        math: control.__m
                        picker: control.picker
                        mirrored: control.__mirrored
                        selected: control.__draft
                        activeDate: control.__active
                        today: control.__today
                        disabledDate: control.disabledDate
                        minDate: control.minDate
                        maxDate: control.maxDate
                        width: implicitWidth
                        height: implicitHeight
                        onPicked: date => control.__pick(date)
                    }

                    // The time panel, with its lineWidth colorSplit border at the start.
                    Item {
                        visible: control.showTime && panel.mode === "date"
                        width: timePanel.implicitWidth + control.__t.lineWidth
                        height: timePanel.implicitHeight

                        Rectangle {
                            x: control.__mirrored ? parent.width - width : 0
                            width: control.__t.lineWidth
                            height: parent.height
                            color: control.__t.colorSplit
                        }

                        PickerTimePanel {
                            id: timePanel
                            x: control.__mirrored ? 0 : control.__t.lineWidth
                            width: implicitWidth
                            height: implicitHeight
                            token: control.__t
                            mirrored: control.__mirrored
                            showHeader: true
                            title: control.__m.format(control.__draft, control.__timeFormat)
                            contentHeight: panel.implicitHeight - panel.__headerHeight
                            value: control.__draft
                            baseDate: panel.viewDate
                            showHour: /[Hh]/.test(control.__timeFormat)
                            showMinute: /m/.test(control.__timeFormat)
                            showSecond: /s/.test(control.__timeFormat)
                            use12Hours: /AP/.test(control.__timeFormat)
                            onPicked: date => {
                                control.__pending = date
                                if (control.needConfirm)
                                    control.__syncText()
                                else
                                    control.__setValue(date)
                            }
                        }
                    }
                }

                PickerFooter {
                    readonly property bool dates: control.picker === "date" && panel.mode === "date"
                    visible: dates && (control.showTime || control.showToday)
                    width: parent.width
                    token: control.__t
                    mirrored: control.__mirrored
                    linkText: !control.showToday ? "" : control.showTime ? qsTr("Now") : qsTr("Today")
                    linkEnabled: !control.__isDisabled(control.__today)
                    showOk: control.needConfirm
                    okEnabled: control.__m.isDate(control.__pending)
                    onLinkClicked: {
                        const now = new Date()
                        control.__pending = control.showTime ? now : control.__m.startOfDay(now)
                        control.__setValue(control.__pending)
                        control.open = false
                    }
                    onOkClicked: control.__confirm()
                }
            }
        }
    }
}
