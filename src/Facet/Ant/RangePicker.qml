// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design RangePicker (DatePicker.RangePicker): start and end inputs
// joined by an arrow, antd's active bar under the input being filled, and a
// panel of two months (years, decades) with the range band.
//
//     RangePicker { onChanged: (range, texts) => console.log(range[0], range[1]) }
//     RangePicker { value: [new Date(2026, 11, 8), new Date(2026, 11, 15)] }
//     RangePicker { picker: "month" }              // "week", "quarter", "year" too
//     RangePicker { presets: [ { label: "Last 7 Days", value: [weekAgo, today] } ] }
//
// `value` is [start, end] (JS Dates) or null. Picking the start moves on to
// the end; picking an end before the start swaps them, like antd. While the
// end is picked, the band follows the pointer. changed(range, strings)
// fires with the new [start, end] and their texts. Typing dates in the
// inputs and pressing Enter takes them; Escape closes the panel.
// format, disabledDate, minDate, maxDate, allowClear, presets, open,
// Ant.variant, Ant.status and Ant.size work as on DatePicker.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Control {
    id: control

    property var value: null
    // "date", "week", "month", "quarter" or "year".
    property string picker: "date"
    // A Qt date format; empty uses antd's default for the picker.
    property string format
    property bool allowClear: true
    property var disabledDate: null
    property var minDate: null
    property var maxDate: null
    // [{ label, value: [start, end] }]; value may be a function returning it.
    property var presets: []
    property var placeholderText: picker === "week" ? [qsTr("Start week"), qsTr("End week")]
                                : picker === "month" ? [qsTr("Start month"), qsTr("End month")]
                                : picker === "quarter" ? [qsTr("Start quarter"), qsTr("End quarter")]
                                : picker === "year" ? [qsTr("Start year"), qsTr("End year")]
                                : [qsTr("Start date"), qsTr("End date")]
    property bool open
    property string suffixIcon: "CalendarOutlined"
    property string separatorIcon: "SwapRightOutlined"

    signal changed(var range, var strings)

    readonly property string displayFormat: format.length > 0 ? format
        : picker === "week" ? "gggg-wo"
        : picker === "month" ? "yyyy-MM"
        : picker === "quarter" ? "yyyy-'Q'q"
        : picker === "year" ? "yyyy" : "yyyy-MM-dd"
    // The input being filled: 0 (start) or 1 (end).
    readonly property int activeIndex: __activeIndex

    readonly property AntToken __t: Ant.token
    readonly property DateMath __m: DateMath {
        locale: control.locale
    }
    readonly property string __unit: picker === "week" ? "week" : picker
    property int __activeIndex: 0
    property var __draft: [null, null]
    property int __hoveredPreset: -1
    readonly property bool __focused: startInput.activeFocus || endInput.activeFocus
    readonly property bool __active: __focused || popup.visible

    readonly property real __height: Ant.size === Ant.Small ? __t.controlHeightSM
                                   : Ant.size === Ant.Large ? __t.controlHeightLG : __t.controlHeight
    readonly property real __radius: Ant.variant === Ant.Underlined ? 0
                                   : Ant.size === Ant.Small ? __t.borderRadiusSM
                                   : Ant.size === Ant.Large ? __t.borderRadiusLG : __t.borderRadius
    readonly property real __paddingInline: Ant.size === Ant.Small ? __t.controlPaddingHorizontalSM
                                          : Ant.size === Ant.Large ? __t.controlPaddingHorizontal
                                          : __t.paddingSM
    readonly property real __fontSize: Ant.size === Ant.Large ? __t.fontSizeLG : __t.fontSize
    readonly property int __inputSize: Math.max(10, displayFormat.replace(/AP|ap/g, "A").length) + 2
    readonly property real __inputWidth: Math.round(__fontSize * (0.5795 * (__inputSize - 1) + 1.914))
    // The arrow between the inputs: fontSizeLG wide, paddingXS on each side.
    readonly property real __separatorWidth: __t.fontSizeLG + 2 * __t.paddingXS
    readonly property real __suffixWidth: __t.paddingXS / 2 + __t.fontSize

    readonly property InputColors __colors: InputColors {
        token: control.__t
        variant: control.Ant.variant
        status: control.Ant.status
        hovered: control.hovered
        focused: control.__active
        enabled: control.enabled
    }

    // The range drawn in the panels: the draft, or the preview while the
    // other end is picked (or a preset is hovered).
    readonly property var __shown: {
        if (__hoveredPreset >= 0)
            return __presetValue(__hoveredPreset) || [null, null]
        const d = __draft
        const h = panelLeft.hoverDate || panelRight.hoverDate
        if (popup.visible && __m.isDate(h) && panelLeft.mode === __baseMode) {
            if (__activeIndex === 1 && __m.isDate(d[0]))
                return [d[0], h]
            if (__activeIndex === 0 && __m.isDate(d[1]))
                return [h, d[1]]
        }
        return d
    }
    readonly property var __shownOrdered: {
        const s = __shown
        if (__m.isDate(s[0]) && __m.isDate(s[1]) && __m.compare(s[0], s[1], __unit === "week" ? "date" : __unit) > 0)
            return [s[1], s[0]]
        return s
    }
    readonly property string __baseMode: picker === "week" ? "week" : picker
    // The panels' step: one month for days, one year for months, ...
    readonly property var __panelStep: ({ date: 1, week: 1, month: 12, quarter: 12, year: 120, decade: 1200 })

    implicitWidth: 2 * __paddingInline + 2 * __inputWidth + __separatorWidth + __suffixWidth
    implicitHeight: __height
    hoverEnabled: true
    font.pixelSize: __fontSize
    Accessible.role: Accessible.ComboBox

    background: InputBackground {
        implicitHeight: control.__height
        colors: control.__colors
        radius: control.__radius
    }

    // ---- Inputs --------------------------------------------------------------------

    component RangeInput: TextField {
        id: input
        required property int index
        readonly property bool typing: __typingFlag
        property bool __typingFlag
        readonly property bool previewing: control.__previewing(index)

        width: control.__inputWidth
        height: control.height
        leftPadding: 0
        rightPadding: 0
        background: null
        // While previewing, the input shows the hovered date in the placeholder color.
        color: previewing ? "transparent" : control.__colors.text
        placeholderTextColor: previewing ? "transparent" : control.__t.colorTextPlaceholder
        placeholderText: control.placeholderText[index] || ""
        horizontalAlignment: control.mirrored ? TextInput.AlignRight : TextInput.AlignLeft

        Text {
            visible: input.previewing
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            text: control.__m.format(control.__shownOrdered[input.index], control.displayFormat)
            font: input.font
            color: control.__t.colorTextPlaceholder
            elide: Text.ElideRight
            horizontalAlignment: input.horizontalAlignment
        }

        onPressed: control.__activate(index)
        onActiveFocusChanged: {
            if (activeFocus)
                control.__activate(index)
            else
                Qt.callLater(control.__focusLost)
        }
        onTextEdited: {
            __typingFlag = true
            const d = control.__m.parse(text, control.displayFormat)
            if (d !== null && popup.visible)
                control.__showDate(d)
        }
        Keys.onPressed: event => control.__key(event)
    }

    function __previewing(index: int): bool {
        if (!popup.visible)
            return false
        const shown = __shownOrdered[index]
        return __m.isDate(shown) && !__sameDate(shown, __draft[index])
    }

    RangeInput {
        id: startInput
        index: 0
        x: control.mirrored ? control.width - control.__paddingInline - width : control.__paddingInline
    }

    Icon {
        id: separator
        x: control.mirrored ? endInput.x + endInput.width + control.__t.paddingXS
                            : startInput.x + startInput.width + control.__t.paddingXS
        anchors.verticalCenter: parent.verticalCenter
        name: control.separatorIcon
        size: control.__t.fontSizeLG
        color: control.__active ? control.__t.colorIcon : control.__t.colorTextQuaternary
        rotation: control.mirrored ? 180 : 0
    }

    RangeInput {
        id: endInput
        index: 1
        x: control.mirrored ? startInput.x - control.__separatorWidth - width
                            : startInput.x + startInput.width + control.__separatorWidth
    }

    PickerSuffix {
        x: control.mirrored ? control.__paddingInline : control.width - width - control.__paddingInline
        anchors.verticalCenter: parent.verticalCenter
        token: control.__t
        icon: control.suffixIcon
        clearable: control.allowClear && control.enabled
                   && (startInput.text.length > 0 || endInput.text.length > 0)
                   && (control.hovered || control.__focused)
        onCleared: control.clearValue()
    }

    // antd's active bar: lineWidthBold under the input being filled.
    Rectangle {
        readonly property Item target: control.__activeIndex === 0 ? startInput : endInput
        x: target.x
        y: control.height - height
        width: target.width
        height: control.__t.lineWidthBold
        color: control.Ant.status === Ant.Error ? control.__t.colorError
             : control.Ant.status === Ant.Warning ? control.__t.colorWarning : control.__t.colorPrimary
        opacity: control.__active && control.Ant.variant !== Ant.Borderless ? 1 : 0

        Behavior on x {
            NumberAnimation { duration: control.__t.motionDurationSlow; easing.type: Easing.OutQuad }
        }
        Behavior on opacity {
            NumberAnimation { duration: control.__t.motionDurationSlow; easing.type: Easing.OutQuad }
        }
    }

    // ---- Behaviour -------------------------------------------------------------------

    function clearValue() {
        __draft = [null, null]
        __setValue(null)
        if (open)
            open = false
    }

    function __sameDate(a: var, b: var): bool {
        if (!__m.isDate(a) || !__m.isDate(b))
            return !__m.isDate(a) && !__m.isDate(b)
        return a.getTime() === b.getTime()
    }
    function __pair(v: var): var {
        return __m.isList(v) ? [__m.isDate(v[0]) ? v[0] : null, __m.isDate(v[1]) ? v[1] : null] : [null, null]
    }
    function __syncText() {
        const v = popup.visible ? __draft : __pair(value)
        startInput.text = __m.format(v[0], displayFormat)
        endInput.text = __m.format(v[1], displayFormat)
        startInput.__typingFlag = false
        endInput.__typingFlag = false
    }
    function __setValue(range: var) {
        const next = __m.isList(range) && __m.isDate(range[0]) && __m.isDate(range[1]) ? [range[0], range[1]] : null
        const old = __pair(value)
        const differs = next === null ? value !== null : !(__sameDate(next[0], old[0]) && __sameDate(next[1], old[1]))
        value = next
        __draft = __pair(next)
        __syncText()
        if (differs)
            changed(next, next ? [__m.format(next[0], displayFormat), __m.format(next[1], displayFormat)] : ["", ""])
    }
    function __presetValue(index: int): var {
        const p = presets[index]
        const v = p && typeof p.value === "function" ? p.value() : p ? p.value : null
        return __m.isList(v) && __m.isDate(v[0]) && __m.isDate(v[1]) ? [v[0], v[1]] : null
    }
    function __activate(index: int) {
        __activeIndex = index
        if (!open)
            open = true
        const d = __draft[index]
        if (__m.isDate(d))
            __showDate(d)
    }
    // Shows `d` in the left panel unless one of the panels shows it already.
    function __showDate(d: var) {
        const unit = panelLeft.mode === "date" || panelLeft.mode === "week" ? "month"
                   : panelLeft.mode === "decade" ? "decade" : "year"
        if (__m.same(d, panelLeft.viewDate, unit) || __m.same(d, panelRight.viewDate, unit))
            return
        __setView(d)
    }
    function __setView(d: var) {
        panelLeft.viewDate = d
        panelRight.viewDate = __m.addMonths(d, __panelStep[panelLeft.mode] || 1)
    }
    function __setMode(mode: string, viewDate: var) {
        panelLeft.mode = mode
        panelRight.mode = mode
        __setView(viewDate)
    }
    function __isDisabled(d: var): bool {
        return panelLeft.isDisabledCell(d, __unit === "week" ? "date" : __unit)
    }
    function __pick(d: var) {
        const i = __activeIndex
        const next = __draft.slice()
        next[i] = d
        const unit = __unit === "week" ? "date" : __unit
        if (__m.isDate(next[0]) && __m.isDate(next[1]) && __m.compare(next[0], next[1], unit) > 0)
            next.reverse()
        __draft = next
        __syncText()
        if (i === 0) {
            __activeIndex = 1
            endInput.forceActiveFocus()
        } else if (__m.isDate(next[0])) {
            __setValue(next)
            open = false
        } else {
            __activeIndex = 0
            startInput.forceActiveFocus()
        }
    }
    // Takes the typed texts; false (and the texts restored) when invalid.
    function __commitTyped(): bool {
        if (!startInput.typing && !endInput.typing)
            return true
        const texts = [startInput.text.trim(), endInput.text.trim()]
        if (texts[0].length === 0 && texts[1].length === 0 && allowClear) {
            __setValue(null)
            return true
        }
        const d = texts.map(t => __m.parse(t, displayFormat))
        if (d[0] !== null && d[1] !== null && !__isDisabled(d[0]) && !__isDisabled(d[1])) {
            __setValue(__m.compare(d[0], d[1], "date") > 0 ? [d[1], d[0]] : d)
            return true
        }
        __syncText()
        return false
    }
    function __key(event: var) {
        const enter = event.key === Qt.Key_Return || event.key === Qt.Key_Enter
        if (event.key === Qt.Key_Escape && open) {
            open = false
            event.accepted = true
        } else if (enter) {
            if (startInput.typing || endInput.typing) {
                if (__commitTyped())
                    open = false
            } else if (!open) {
                open = true
            }
            event.accepted = true
        } else if (event.key === Qt.Key_Down && !open) {
            open = true
            event.accepted = true
        }
    }

    // Focus moving from one input to the other passes through "neither".
    function __focusLost() {
        if (!__focused) {
            __commitTyped()
            open = false
        }
    }
    onOpenChanged: {
        if (open && !enabled) {
            open = false
        } else if (open && !popup.visible) {
            __draft = __pair(value)
            __hoveredPreset = -1
            const base = __m.isDate(__draft[__activeIndex]) ? __draft[__activeIndex]
                       : __m.isDate(__draft[0]) ? __draft[0] : new Date()
            __setMode(__baseMode, __activeIndex === 1 && __m.isDate(__draft[1]) && !__m.isDate(__draft[0])
                                  ? __m.addMonths(base, -(__panelStep[__baseMode] || 1)) : base)
            panelLeft.today = new Date()
            panelRight.today = panelLeft.today
            popup.above = __opensAbove()
            popup.open()
            if (!__focused)
                (__activeIndex === 0 ? startInput : endInput).forceActiveFocus()
        } else if (!open && popup.visible) {
            popup.close()
        }
    }
    onValueChanged: {
        __draft = __pair(value)
        __syncText()
    }
    onDisplayFormatChanged: __syncText()
    Component.onCompleted: {
        __draft = __pair(value)
        __syncText()
    }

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

        x: control.mirrored ? control.width - width : 0
        y: above ? -height - control.__t.paddingXXS : control.height + control.__t.paddingXXS
        // The arrow points at the input being filled.
        arrowX: {
            const target = control.__activeIndex === 0 ? startInput : endInput
            const offset = control.__paddingInline * 1.5
            return control.mirrored ? target.x + target.width - offset - control.__t.sizePopupArrow - x
                                    : target.x - control.__paddingInline + offset - x
        }

        onClosed: {
            control.open = false
            control.__hoveredPreset = -1
            control.__draft = control.__pair(control.value)
            control.__syncText()
        }

        contentItem: Row {
            layoutDirection: control.mirrored ? Qt.RightToLeft : Qt.LeftToRight

            PickerPresets {
                visible: control.presets.length > 0
                height: parent.height
                token: control.__t
                mirrored: control.mirrored
                presets: control.presets
                onHovered: index => control.__hoveredPreset = index
                onPicked: index => {
                    control.__hoveredPreset = -1
                    control.__setValue(control.__presetValue(index))
                    control.open = false
                }
            }

            DatePanel {
                id: panelLeft
                objectName: "panelLeft"
                token: control.__t
                math: control.__m
                picker: control.picker
                mirrored: control.mirrored
                rangeStart: control.__shownOrdered[0]
                rangeEnd: control.__shownOrdered[1]
                selected: control.__m.isDate(control.__shownOrdered[0]) ? control.__shownOrdered[0] : control.__shownOrdered[1]
                disabledDate: control.disabledDate
                minDate: control.minDate
                maxDate: control.maxDate
                showNext: false
                showSuperNext: false
                width: implicitWidth
                height: Math.max(implicitHeight, panelRight.implicitHeight)
                onPicked: date => control.__pick(date)
                onPanelChanged: (date, mode) => control.__setMode(mode, date)
            }

            DatePanel {
                id: panelRight
                objectName: "panelRight"
                token: control.__t
                math: control.__m
                picker: control.picker
                mirrored: control.mirrored
                rangeStart: control.__shownOrdered[0]
                rangeEnd: control.__shownOrdered[1]
                selected: panelLeft.selected
                disabledDate: control.disabledDate
                minDate: control.minDate
                maxDate: control.maxDate
                showPrev: false
                showSuperPrev: false
                width: implicitWidth
                height: panelLeft.height
                onPicked: date => control.__pick(date)
                onPanelChanged: (date, mode) => control.__setMode(mode, control.__m.addMonths(date, -(control.__panelStep[mode] || 1)))
            }
        }
    }
}
