// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design TimePicker: an input that opens antd's time columns.
//
//     TimePicker { onChanged: (time, text) => console.log(text) }
//     TimePicker { value: new Date(2026, 11, 10, 12, 8, 23) }
//     TimePicker { format: "HH:mm" }                // hours and minutes only
//     TimePicker { use12Hours: true }               // "hh:mm:ss AP" and an AM / PM column
//     TimePicker { minuteStep: 15; secondStep: 10 }
//     TimePicker { disabledHours: () => [0, 1, 2, 3, 4, 5, 6] }
//
// `value` is a JS Date (its time of day counts) or null. Clicking a cell
// changes the time on show; OK or Enter confirms it and changed(time,
// timeString) fires, while closing the panel any other way drops it
// (antd's needConfirm; with needConfirm: false every click counts). "Now"
// takes the current time. With the panel open, Left / Right pick a column
// and Up / Down move its value.
//
// `format` is a Qt time format: antd's "HH:mm:ss" stays, "hh:mm:ss A"
// becomes "hh:mm:ss AP". The columns follow it. disabledHours(),
// disabledMinutes(hour) and disabledSeconds(hour, minute) return the
// values that cannot be picked. Typing a time and pressing Enter (or
// leaving the field) takes it. Ant.variant, Ant.status and Ant.size work as
// on TextField.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

TextField {
    id: control

    property var value: null
    property bool use12Hours
    // A Qt time format.
    property string format: use12Hours ? "hh:mm:ss AP" : "HH:mm:ss"
    property int hourStep: 1
    property int minuteStep: 1
    property int secondStep: 1
    property var disabledHours: null
    property var disabledMinutes: null
    property var disabledSeconds: null
    property bool showNow: true
    property bool needConfirm: true
    property bool allowClear: true
    property bool open
    property var locale: Qt.locale()
    property string suffixIcon: "ClockCircleOutlined"

    signal changed(var time, string timeString)

    readonly property DateMath __m: DateMath {
        locale: control.locale
    }
    readonly property string __tokens: format.replace(/'[^']*'/g, "")
    readonly property bool __mirrored: LayoutMirroring.enabled
    property var __pending: null
    property bool __typing
    // The column Left / Right moved to (-1: none yet).
    property int __activeColumn: -1
    readonly property var __draft: needConfirm && open ? __pending : value

    // antd's <input size>: the format's length + 2, at least 10.
    readonly property int __inputSize: Math.max(8, format.replace(/AP|ap/g, "A").length) + 2
    readonly property real __inputWidth: Math.round(font.pixelSize * (0.5795 * (__inputSize - 1) + 1.914))
    readonly property real __suffixWidth: __t.paddingXS / 2 + __t.fontSize

    implicitWidth: __inputWidth + leftPadding + rightPadding
    leftPadding: __paddingInline + (__mirrored ? __suffixWidth : 0)
    rightPadding: __paddingInline + (__mirrored ? 0 : __suffixWidth)
    placeholderText: qsTr("Select time")
    __colors.focused: activeFocus || popup.visible
    Accessible.role: Accessible.ComboBox

    PickerSuffix {
        x: control.__mirrored ? control.__paddingInline : control.width - width - control.__paddingInline
        anchors.verticalCenter: parent.verticalCenter
        token: control.__t
        icon: control.suffixIcon
        clearable: control.allowClear && control.enabled && !control.readOnly && control.text.length > 0
                   && (control.hovered || control.activeFocus)
        onCleared: control.clearValue()
    }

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
        text = __m.format(needConfirm && open ? __pending : value, format)
        __typing = false
    }
    function __setValue(d: var) {
        const next = __m.isDate(d) ? d : null
        const differs = !__sameValue(next, value)
        value = next
        __syncText()
        if (differs)
            changed(next, __m.format(next, format))
    }
    // The time of `time` on the day of the value (or today).
    function __onDay(time: var): var {
        const day = __m.isDate(value) ? value : new Date()
        return new Date(day.getFullYear(), day.getMonth(), day.getDate(),
                        time.getHours(), time.getMinutes(), time.getSeconds())
    }
    function __isDisabled(d: var): bool {
        const has = (fn, v, a, b) => {
            if (typeof fn !== "function")
                return false
            const r = fn(a, b)
            return control.__m.isList(r) && Array.prototype.indexOf.call(r, v) >= 0
        }
        return has(disabledHours, d.getHours(), 0, 0)
            || has(disabledMinutes, d.getMinutes(), d.getHours(), 0)
            || has(disabledSeconds, d.getSeconds(), d.getHours(), d.getMinutes())
    }
    function __commitTyped(): bool {
        if (!__typing)
            return true
        const t = text.trim()
        if (t.length === 0 && allowClear) {
            __pending = null
            __setValue(null)
            return true
        }
        const parsed = __m.parse(t, format)
        if (parsed !== null) {
            const d = __onDay(parsed)
            if (!__isDisabled(d)) {
                __setValue(d)
                return true
            }
        }
        __syncText()
        return false
    }
    function __take(d: var) {
        if (needConfirm) {
            __pending = d
            __syncText()
        } else {
            __pending = d
            __setValue(d)
        }
    }
    function __confirm() {
        if (!__m.isDate(__pending))
            return
        __setValue(__pending)
        open = false
    }
    // Up / Down on the active column.
    function __step(direction: int) {
        const columns = panel.columns
        if (columns.length === 0)
            return
        if (__activeColumn < 0)
            __activeColumn = 0
        const unit = columns[__activeColumn]
        const base = __m.isDate(__draft) ? __draft : __onDay(new Date(2000, 0, 1, 0, 0, 0))
        let h = base.getHours(), m = base.getMinutes(), s = base.getSeconds()
        const wrap = (v, n) => (v % n + n) % n
        if (unit === "hour")
            h = wrap(h + direction * Math.max(1, hourStep), 24)
        else if (unit === "minute")
            m = wrap(m + direction * Math.max(1, minuteStep), 60)
        else if (unit === "second")
            s = wrap(s + direction * Math.max(1, secondStep), 60)
        else
            h = wrap(h + 12, 24)
        __take(new Date(base.getFullYear(), base.getMonth(), base.getDate(), h, m, s))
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
        const back = control.__mirrored ? 1 : -1
        switch (event.key) {
        case Qt.Key_Escape:
            control.open = false
            break
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (control.__typing) {
                if (control.__commitTyped())
                    control.open = false
            } else if (control.needConfirm) {
                control.__confirm()
            } else {
                control.open = false
            }
            break
        case Qt.Key_Left:
        case Qt.Key_Right: {
            const n = panel.columns.length
            const step = event.key === Qt.Key_Left ? back : -back
            control.__activeColumn = control.__activeColumn < 0 ? 0
                                   : Math.max(0, Math.min(n - 1, control.__activeColumn + step))
            break
        }
        case Qt.Key_Up:
            control.__step(-1)
            break
        case Qt.Key_Down:
            control.__step(1)
            break
        default:
            return
        }
        event.accepted = true
    }

    onPressed: {
        if (!open)
            open = true
    }
    onTextEdited: __typing = true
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
            __pending = __m.copy(value)
            __activeColumn = -1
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
    onFormatChanged: __syncText()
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
            control.__pending = control.__m.copy(control.value)
            if (!control.__typing)
                control.__syncText()
        }

        contentItem: Column {
            PickerTimePanel {
                id: panel
                objectName: "panel"
                width: implicitWidth
                height: implicitHeight
                token: control.__t
                mirrored: control.__mirrored
                value: control.__draft
                activeColumn: control.__activeColumn
                showHour: /[Hh]/.test(control.__tokens)
                showMinute: /m/.test(control.__tokens)
                showSecond: /s/.test(control.__tokens)
                use12Hours: control.use12Hours || /[aA]/.test(control.__tokens)
                hourStep: control.hourStep
                minuteStep: control.minuteStep
                secondStep: control.secondStep
                disabledHours: control.disabledHours
                disabledMinutes: control.disabledMinutes
                disabledSeconds: control.disabledSeconds
                onPicked: date => control.__take(control.__onDay(date))
            }
            PickerFooter {
                visible: control.showNow || control.needConfirm
                width: Math.max(panel.width, implicitWidth)
                token: control.__t
                mirrored: control.__mirrored
                linkText: control.showNow ? qsTr("Now") : ""
                showOk: control.needConfirm
                okEnabled: control.__m.isDate(control.__pending)
                onLinkClicked: {
                    control.__pending = new Date()
                    control.__setValue(control.__pending)
                    control.open = false
                }
                onOkClicked: control.__confirm()
            }
        }
    }
}
