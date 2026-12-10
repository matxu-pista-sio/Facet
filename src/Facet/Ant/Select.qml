// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Select with antd's `options` API: single, multiple and tags
// modes, search, clear, tag limits and option groups. (ComboBox stays the
// Qt-model single select.)
//
//     Select { options: ["Jack", "Lucy", "Tom"]; placeholder: "Select a person" }
//     Select {
//         mode: "multiple"
//         allowClear: true
//         placeholder: "Please select"
//         options: [ { label: "Jack", value: "jack" }, { label: "Lucy", value: "lucy" },
//                    { label: "Tom", value: "tom", disabled: true } ]
//         value: ["jack"]
//         onChanged: (value, option) => console.log(value)
//     }
//     Select { mode: "tags"; tokenSeparators: [","]; placeholder: "Add tags" }
//     Select { options: [ { label: "Manager", options: ["Jack", "Lucy"] } ] }    // groups
//     Select { mode: "multiple"; maxTagCount: 2; options: ... }   // "+ N ..." for the rest
//     Select { showSearch: true; optionFilterProp: "label"; options: ... }
//
// options: strings or numbers, { label, value, disabled } objects, or groups
// { label, options: [...] }. value: the selected value (single mode) or an
// array of values (multiple / tags); selecting changes it and emits
// changed(value, option). mode "tags" also accepts typed values.
//
// showSearch (on by default in multiple / tags) filters while typing. Like
// antd, the default filter matches the option value (and group titles);
// optionFilterProp: "label" matches labels instead, filterOption takes a
// function(input, option) or false. maxTagCount: a number or "responsive"
// (as many tags as fit on one line). notFoundContent: undefined shows antd's
// empty state, a string replaces its text, null hides the dropdown.
// Ant.variant, Ant.status and Ant.size work as on ComboBox.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Control {
    id: control

    property var options: []
    // "" (single), "multiple" or "tags".
    property string mode: ""
    property var value
    property string placeholder
    property bool allowClear
    property bool showSearch: __multiple
    // true (antd's filter), false (show all) or function(input, option) -> bool.
    property var filterOption: true
    property string optionFilterProp
    // A number (-1: no limit) or "responsive".
    property var maxTagCount: -1
    // "+ N ..." by default; a string, or function(omittedValues) -> string.
    property var maxTagPlaceholder
    property int maxCount: -1
    property var tokenSeparators: []
    property bool loading
    property var notFoundContent
    // An Ant icon name replacing the arrow.
    property string suffixIcon
    property bool open
    property real listHeight: 256
    // true: as wide as the select; a number: that width (at least the
    // select's); false: as wide as the options.
    property var popupMatchSelectWidth: true
    property bool autoClearSearchValue: true
    readonly property string searchValue: __search

    signal changed(var value, var option)
    signal searched(string text)
    signal selected(var value, var option)
    signal deselected(var value, var option)
    signal cleared()

    readonly property AntToken __t: Ant.token
    readonly property bool __multiple: mode === "multiple" || mode === "tags"
    readonly property bool __tags: mode === "tags"
    readonly property real __height: Ant.size === Ant.Small ? __t.controlHeightSM
                                   : Ant.size === Ant.Large ? __t.controlHeightLG : __t.controlHeight
    readonly property real __radius: Ant.variant === Ant.Underlined ? 0
                                   : Ant.size === Ant.Small ? __t.borderRadiusSM
                                   : Ant.size === Ant.Large ? __t.borderRadiusLG : __t.borderRadius
    // Select padding-horizontal (paddingSM - lineWidth, paddingXS - lineWidth
    // for small) plus the 1px border.
    readonly property real __paddingInline: Ant.size === Ant.Small ? __t.paddingXS : __t.paddingSM
    // The content stops showArrowPaddingInlineEnd (ceil(fontSize * 1.25)) before the edge.
    readonly property real __arrowGap: Math.max(Math.ceil(__t.fontSize * 1.25) - __t.fontSizeIcon, 0)
    // Multiple: tags are multipleItemHeight high with INTERNAL_FIXED_ITEM_MARGIN
    // (2px) around them; the box keeps (height - itemHeight) / 2 to the first tag.
    readonly property real __itemHeight: Ant.size === Ant.Small ? __t.controlHeightXS
                                       : Ant.size === Ant.Large ? __t.controlHeight : __t.controlHeightSM
    readonly property real __itemRadius: Ant.size === Ant.Small ? __t.borderRadiusXS
                                       : Ant.size === Ant.Large ? __t.borderRadius : __t.borderRadiusSM
    readonly property real __itemMargin: 2
    readonly property real __multiPadding: (__height - __itemHeight) / 2
    // The placeholder of a multiple select: inputPaddingHorizontalBase minus
    // the vertical padding and the two borders from the content start.
    readonly property real __multiPlaceholderInset: __t.paddingSM - __t.lineWidth
                                                    - (__multiPadding - __itemMargin - __t.lineWidth) - 2 * __t.lineWidth

    property string __search: ""
    property int __activeRow: -1
    property var __activeValue
    property bool __activeCreate: false
    readonly property bool __hasFocus: activeFocus || searchInput.activeFocus
    readonly property bool __focused: __hasFocus || open
    readonly property bool __hovered: boxHover.hovered

    // ---- Values and options ----------------------------------------------

    readonly property var __values: {
        const v = control.value
        if (v === undefined || v === null)
            return []
        if (control.__multiple && control.__isList(v))
            return control.__toArray(v)
        return [v]
    }
    readonly property bool __hasValue: __values.length > 0
    readonly property bool __maxReached: __multiple && maxCount >= 0 && __values.length >= maxCount

    // value -> normalized option ({ value, label, disabled, raw }).
    readonly property var __byValue: {
        const map = new Map()
        const add = o => {
            const n = control.__normalize(o)
            if (n && !map.has(n.value))
                map.set(n.value, n)
        }
        for (const o of control.__toArray(control.options)) {
            if (control.__isGroup(o))
                control.__toArray(o.options).forEach(add)
            else
                add(o)
        }
        return map
    }

    // The dropdown rows: { kind: "group" | "option", value, label, disabled,
    // grouped, create, raw }, filtered by the search text.
    readonly property var __rows: __buildRows()

    // Lists may arrive as JS arrays or as converted sequences (QVariantList),
    // which Array.isArray does not recognize.
    function __isList(x) {
        return x !== null && typeof x === "object" && typeof x.length === "number"
    }

    function __toArray(x) {
        if (!control.__isList(x))
            return []
        const a = []
        for (let i = 0; i < x.length; ++i)
            a.push(x[i])
        return a
    }

    function __isGroup(o) {
        return o !== null && typeof o === "object" && control.__isList(o.options)
    }

    function __normalize(o) {
        if (o === undefined || o === null)
            return null
        if (typeof o !== "object")
            return { value: o, label: String(o), disabled: false, raw: { value: o, label: String(o) } }
        const label = o.label !== undefined && o.label !== null ? String(o.label) : String(o.value)
        return { value: o.value, label: label, disabled: !!o.disabled, raw: o }
    }

    function __labelFor(v) {
        const o = control.__byValue.get(v)
        return o ? o.label : String(v)
    }

    function __optionFor(v) {
        const o = control.__byValue.get(v)
        return o ? o.raw : { value: v, label: String(v) }
    }

    function __buildRows() {
        const search = control.__search
        const items = []
        for (const o of control.__toArray(control.options)) {
            if (control.__isGroup(o)) {
                const children = []
                for (const c of control.__toArray(o.options)) {
                    const n = control.__normalize(c)
                    if (n)
                        children.push(n)
                }
                items.push({ group: true, label: o.label !== undefined ? String(o.label) : "", raw: o, children: children })
            } else {
                const n = control.__normalize(o)
                if (n)
                    items.push(n)
            }
        }
        // Tags mode: values that are not options become options (antd sorts them).
        if (control.__tags) {
            const extra = control.__values.filter(v => !control.__byValue.has(v))
            extra.sort((a, b) => (a < b ? -1 : a > b ? 1 : 0))
            for (const v of extra)
                items.push(control.__normalize(v))
        }

        let filtered = items
        if (search.length > 0 && control.filterOption !== false) {
            const custom = typeof control.filterOption === "function"
            const upper = search.toUpperCase()
            const prop = control.optionFilterProp
            const has = (x, text) => x !== undefined && x !== null && String(x).toUpperCase().indexOf(text) >= 0
            const matches = item => {
                if (custom)
                    return !!control.filterOption(search, item.raw)
                if (prop.length > 0)
                    return has(item.raw[prop], upper)
                if (item.group)
                    return has(item.label, upper)
                return has(item.value, upper)
            }
            filtered = []
            for (const item of items) {
                if (item.group) {
                    if (matches(item)) {
                        filtered.push(item)
                    } else {
                        const children = item.children.filter(matches)
                        if (children.length > 0)
                            filtered.push({ group: true, label: item.label, raw: item.raw, children: children })
                    }
                } else if (matches(item)) {
                    filtered.push(item)
                }
            }
        }

        const rows = []
        // Tags mode offers the search text itself first, unless an option has
        // that value already.
        if (control.__tags && search.length > 0) {
            let exists = false
            for (const item of filtered) {
                const list = item.group ? item.children : [item]
                for (const c of list) {
                    if (c.value === search || (control.optionFilterProp.length > 0 && c.raw[control.optionFilterProp] === search))
                        exists = true
                }
            }
            const known = control.__byValue.get(search)
            if (!exists && !(known && known.disabled))
                rows.push({ kind: "option", value: search, label: search, disabled: false, grouped: false, create: true,
                            raw: { value: search, label: search } })
        }
        for (const item of filtered) {
            if (item.group) {
                rows.push({ kind: "group", label: item.label, disabled: true, grouped: false, create: false, raw: item.raw })
                for (const c of item.children)
                    rows.push({ kind: "option", value: c.value, label: c.label, disabled: c.disabled, grouped: true,
                                create: false, raw: c.raw })
            } else {
                rows.push({ kind: "option", value: item.value, label: item.label, disabled: item.disabled, grouped: false,
                            create: false, raw: item.raw })
            }
        }
        return rows
    }

    function __isSelected(v) {
        return control.__values.indexOf(v) >= 0
    }

    function __rowEnabled(i) {
        const r = control.__rows[i]
        return r !== undefined && r.kind === "option" && !r.disabled
               && !(control.__maxReached && !control.__isSelected(r.value))
    }

    // ---- Active (keyboard / hovered) option --------------------------------

    function __setActive(i) {
        control.__activeRow = i
        const r = control.__rows[i]
        control.__activeValue = r ? r.value : undefined
        control.__activeCreate = r ? !!r.create : false
        if (i >= 0 && list.count > i)
            list.positionViewAtIndex(i, ListView.Contain)
    }

    function __firstEnabled() {
        for (let i = 0; i < control.__rows.length; ++i) {
            if (control.__rowEnabled(i))
                return i
        }
        return -1
    }

    function __moveActive(step) {
        const n = control.__rows.length
        if (n === 0)
            return
        let i = control.__activeRow
        for (let k = 0; k < n; ++k) {
            i = i < 0 ? (step > 0 ? 0 : n - 1) : (i + step + n) % n
            if (control.__rowEnabled(i)) {
                control.__setActive(i)
                return
            }
        }
    }

    // When the rows change, keep the active option if it is still there.
    on__RowsChanged: {
        for (let i = 0; i < __rows.length; ++i) {
            const r = __rows[i]
            if (r.kind === "option" && r.value === __activeValue && !!r.create === __activeCreate) {
                __activeRow = i
                return
            }
        }
        __setActive(__firstEnabled())
    }

    // ---- Changing the value -------------------------------------------------

    function __choose(row) {
        if (!row || row.kind !== "option" || row.disabled)
            return
        if (!control.__multiple) {
            const same = control.__hasValue && control.__values[0] === row.value
            control.value = row.value
            control.__setSearch("")
            control.open = false
            control.selected(row.value, row.raw)
            if (!same)
                control.changed(row.value, row.raw)
            return
        }
        const values = control.__values.slice()
        const at = values.indexOf(row.value)
        if (at >= 0) {
            values.splice(at, 1)
            control.value = values
            control.deselected(row.value, row.raw)
        } else {
            if (control.__maxReached)
                return
            values.push(row.value)
            control.value = values
            control.selected(row.value, row.raw)
        }
        if (control.autoClearSearchValue)
            control.__setSearch("")
        control.changed(values, values.map(v => control.__optionFor(v)))
    }

    function __remove(v) {
        const values = control.__values.slice()
        const at = values.indexOf(v)
        if (at < 0)
            return
        const option = control.__optionFor(v)
        values.splice(at, 1)
        control.value = values
        control.deselected(v, option)
        control.changed(values, values.map(x => control.__optionFor(x)))
    }

    function __clear() {
        control.__setSearch("")
        if (control.__multiple) {
            control.value = []
            control.cleared()
            control.changed([], [])
        } else {
            control.value = undefined
            control.cleared()
            control.changed(undefined, undefined)
        }
    }

    // ---- Search ---------------------------------------------------------------

    function __setSearch(text) {
        if (searchInput.text !== text)
            searchInput.text = text
        control.__search = text
    }

    function __splitTokens(text) {
        let parts = [text]
        for (const sep of control.__toArray(control.tokenSeparators)) {
            const next = []
            for (const p of parts)
                p.split(sep).forEach(x => next.push(x))
            parts = next
        }
        return parts.map(p => p.trim()).filter(p => p.length > 0)
    }

    function __onSearchEdited(text) {
        const separators = control.__toArray(control.tokenSeparators)
        if (control.__multiple && separators.some(s => s.length > 0 && text.indexOf(s) >= 0)) {
            const values = control.__values.slice()
            for (const part of control.__splitTokens(text)) {
                let v
                if (control.__tags) {
                    v = part
                } else {
                    for (const o of control.__byValue.values()) {
                        if (!o.disabled && (o.label === part || String(o.value) === part)) {
                            v = o.value
                            break
                        }
                    }
                    if (v === undefined)
                        continue
                }
                const known = control.__byValue.get(v)
                if (values.indexOf(v) >= 0 || (known && known.disabled)
                        || (control.maxCount >= 0 && values.length >= control.maxCount))
                    continue
                values.push(v)
                control.selected(v, control.__optionFor(v))
            }
            control.__setSearch("")
            control.value = values
            control.changed(values, values.map(x => control.__optionFor(x)))
            return
        }
        control.__search = text
        control.searched(text)
        // A new search makes the first option active (antd defaultActiveFirstOption).
        control.__setActive(control.__firstEnabled())
        control.open = true
    }

    // ---- Keyboard ----------------------------------------------------------------

    function __handleKey(event) {
        if (!control.enabled)
            return
        switch (event.key) {
        case Qt.Key_Up:
        case Qt.Key_Down:
            if (!control.open)
                control.open = true
            else
                control.__moveActive(event.key === Qt.Key_Down ? 1 : -1)
            event.accepted = true
            break
        case Qt.Key_Enter:
        case Qt.Key_Return:
            if (!control.open) {
                control.open = true
            } else if (control.__activeRow >= 0 && control.__rowEnabled(control.__activeRow)) {
                control.__choose(control.__rows[control.__activeRow])
            }
            event.accepted = true
            break
        case Qt.Key_Space:
            if (!control.showSearch) {
                if (!control.open)
                    control.open = true
                else if (control.__activeRow >= 0 && control.__rowEnabled(control.__activeRow))
                    control.__choose(control.__rows[control.__activeRow])
                event.accepted = true
            }
            break
        case Qt.Key_Escape:
            if (control.open) {
                control.open = false
                event.accepted = true
            }
            break
        case Qt.Key_Tab:
        case Qt.Key_Backtab:
            control.open = false
            break
        case Qt.Key_Backspace:
            if (control.__multiple && control.__search.length === 0 && control.__hasValue) {
                const last = control.__values[control.__values.length - 1]
                const known = control.__byValue.get(last)
                if (!(known && known.disabled))
                    control.__remove(last)
                event.accepted = true
            }
            break
        }
    }

    Keys.onPressed: event => control.__handleKey(event)

    function __boxPressed() {
        if (!control.enabled)
            return
        if (control.showSearch)
            searchInput.forceActiveFocus(Qt.MouseFocusReason)
        else
            control.forceActiveFocus(Qt.MouseFocusReason)
        // A searchable select stays open so a click can place the caret.
        if (!control.open)
            control.open = true
        else if (!control.showSearch)
            control.open = false
    }

    // ---- Opening and closing -----------------------------------------------------

    readonly property bool __popupHasContent: __rows.length > 0 || notFoundContent !== null

    function __syncPopup() {
        if (control.open && control.enabled && control.__popupHasContent) {
            if (!popup.visible)
                popup.open()
        } else if (popup.visible) {
            popup.close()
        }
    }

    onOpenChanged: {
        if (open) {
            // Start on the selected option (single) or the first option.
            let start = -1
            if (!__multiple && __hasValue) {
                for (let i = 0; i < __rows.length; ++i) {
                    if (__rows[i].kind === "option" && __rows[i].value === __values[0])
                        start = i
                }
            }
            __setActive(start >= 0 ? start : __firstEnabled())
        } else if (!__multiple || !__hasFocus) {
            __setSearch("")
        }
        __syncPopup()
    }
    on__PopupHasContentChanged: __syncPopup()
    onEnabledChanged: {
        if (!enabled)
            open = false
    }
    on__HasFocusChanged: {
        if (!__hasFocus) {
            open = false
            __setSearch("")
        }
    }

    // ---- Tags (multiple / tags) ----------------------------------------------------

    FontMetrics {
        id: tagMetrics
        font.pixelSize: control.font.pixelSize
    }

    function __tagWidth(text, closable) {
        return 2 * control.__t.lineWidth + control.__t.paddingXS + tagMetrics.advanceWidth(text)
               + control.__t.paddingXXS + (closable ? 10 : 0) + control.__t.paddingXXS
    }

    function __restText(omitted) {
        const p = control.maxTagPlaceholder
        if (typeof p === "function")
            return String(p(omitted.map(v => ({ value: v, label: control.__labelFor(v) }))))
        if (p !== undefined && p !== null)
            return String(p)
        return "+ " + omitted.length + " ..."
    }

    // "responsive": as many tags as fit on the first line with the rest tag
    // and the 4px search input.
    readonly property int __responsiveCount: {
        if (maxTagCount !== "responsive")
            return -1
        const available = tagFlow.width
        const vals = __values
        const slot = 2 * __itemMargin
        let used = 0
        for (let i = 0; i < vals.length; ++i) {
            const closable = enabled && !(__byValue.get(vals[i]) && __byValue.get(vals[i]).disabled)
            const w = Math.min(__tagWidth(__labelFor(vals[i]), closable), available - 4) + slot
            const rest = i + 1 < vals.length ? __tagWidth(__restText(vals.slice(i + 1)), false) + slot : 0
            if (used + w + rest + 4 > available)
                return i
            used += w
        }
        return vals.length
    }

    readonly property var __tagModel: {
        const vals = __values
        let count = vals.length
        if (typeof maxTagCount === "number" && maxTagCount >= 0)
            count = Math.min(count, maxTagCount)
        else if (maxTagCount === "responsive")
            count = Math.max(0, __responsiveCount)
        const tags = []
        for (let i = 0; i < count; ++i) {
            const known = __byValue.get(vals[i])
            tags.push({ value: vals[i], label: __labelFor(vals[i]), closable: !(known && known.disabled), rest: false })
        }
        if (count < vals.length)
            tags.push({ value: undefined, label: __restText(vals.slice(count)), closable: false, rest: true })
        return tags
    }

    // ---- Look ------------------------------------------------------------------------

    readonly property InputColors __colors: InputColors {
        token: control.__t
        variant: control.Ant.variant
        status: control.Ant.status
        hovered: control.__hovered
        focused: control.__focused
        enabled: control.enabled
    }

    readonly property bool __clearVisible: allowClear && enabled && (__hasValue || __search.length > 0)
                                           && (__hovered || __hasFocus)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: __multiple ? __multiPadding + (mirrored ? __t.fontSizeIcon + __arrowGap + __paddingInline - __multiPadding : 0)
                            : __paddingInline + (mirrored ? __t.fontSizeIcon + __arrowGap : 0)
    rightPadding: __multiple ? (mirrored ? __multiPadding : __paddingInline + __t.fontSizeIcon + __arrowGap)
                             : __paddingInline + (mirrored ? 0 : __t.fontSizeIcon + __arrowGap)
    topPadding: __multiple ? __multiPadding - __itemMargin : 0
    bottomPadding: topPadding

    font.pixelSize: Ant.size === Ant.Large ? __t.fontSizeLG : __t.fontSize
    hoverEnabled: true
    focusPolicy: showSearch ? Qt.NoFocus : Qt.StrongFocus

    Accessible.role: Accessible.ComboBox
    Accessible.name: __hasValue ? __values.map(v => __labelFor(v)).join(", ") : placeholder
    Accessible.focusable: true

    HoverHandler {
        id: boxHover
        enabled: control.enabled
        cursorShape: !control.enabled ? Qt.ForbiddenCursor : control.showSearch ? Qt.IBeamCursor : Qt.PointingHandCursor
    }

    background: InputBackground {
        implicitWidth: control.__multiple ? 200 : 120
        implicitHeight: control.__height
        colors: control.__colors
        radius: control.__radius
        duration: control.__t.motionDurationSlow
    }

    // Presses anywhere on the box open the dropdown. QQuickControl accepts
    // presses itself, so this is a child above it; the content (with the
    // tags' remove buttons and the search input) and the suffix (with the
    // clear button) are stacked above this.
    MouseArea {
        anchors.fill: parent
        enabled: control.enabled
        onPressed: control.__boxPressed()
    }

    SelectSuffix {
        z: 2
        x: control.mirrored ? control.__paddingInline : control.width - width - control.__paddingInline
        y: (control.height - height) / 2
        token: control.__t
        iconName: control.suffixIcon.length > 0 ? control.suffixIcon
                : control.loading ? "LoadingOutlined"
                : control.open && control.showSearch ? "SearchOutlined" : "DownOutlined"
        spin: control.loading && control.suffixIcon.length === 0
        clearVisible: control.__clearVisible
        onClearClicked: control.__clear()
    }

    contentItem: Item {
        z: 1
        implicitWidth: control.__multiple ? 0 : valueText.implicitWidth
        implicitHeight: control.__multiple ? tagFlow.implicitHeight : valueText.implicitHeight

        // ---- Single: the value (dimmed while open) and the search input ----
        Text {
            id: valueText
            visible: !control.__multiple && control.__hasValue
            width: parent.width
            height: parent.height
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: control.mirrored ? Text.AlignRight : Text.AlignLeft
            elide: Text.ElideRight
            text: control.__hasValue ? control.__labelFor(control.__values[0]) : ""
            font: control.font
            color: control.__colors.text
            opacity: control.__search.length > 0 ? 0 : control.open ? 0.25 : 1

            Behavior on opacity {
                NumberAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
            }
        }

        Text {
            id: placeholderText
            visible: !control.__hasValue && control.__search.length === 0 && control.placeholder.length > 0
            x: control.__multiple ? (control.mirrored ? 0 : control.__multiPlaceholderInset) : 0
            width: parent.width - (control.__multiple ? control.__multiPlaceholderInset : 0)
            height: parent.height
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: control.mirrored ? Text.AlignRight : Text.AlignLeft
            elide: Text.ElideRight
            text: control.placeholder
            font: control.font
            color: control.__t.colorTextPlaceholder
        }

        Item {
            id: singleSlot
            visible: !control.__multiple
            anchors.fill: parent
        }

        // ---- Multiple: tags, then the search input ----
        Flow {
            id: tagFlow
            visible: control.__multiple
            width: parent.width
            spacing: 0
            layoutDirection: control.mirrored ? Qt.RightToLeft : Qt.LeftToRight

            Repeater {
                model: control.__multiple ? control.__tagModel : []

                delegate: Item {
                    id: tagSlot
                    required property var modelData

                    width: tag.width + 2 * control.__itemMargin
                    height: control.__itemHeight + 2 * control.__itemMargin

                    SelectTag {
                        id: tag
                        x: control.mirrored ? 2 * control.__itemMargin : 0
                        y: control.__itemMargin
                        width: implicitWidth
                        token: control.__t
                        enabled: control.enabled
                        mirrored: control.mirrored
                        text: tagSlot.modelData.label
                        closable: control.enabled && !tagSlot.modelData.rest && tagSlot.modelData.closable
                        filled: control.Ant.variant === Ant.Filled
                        itemHeight: control.__itemHeight
                        radius: control.__itemRadius
                        fontPixelSize: control.font.pixelSize
                        maximumWidth: tagFlow.width - 4 - 2 * control.__itemMargin
                        onRemoveClicked: control.__remove(tagSlot.modelData.value)
                    }
                }
            }

            Item {
                id: multipleSlot
                width: Math.min(tagFlow.width, Math.max(4, searchInput.contentWidth + 2))
                height: control.__itemHeight + 2 * control.__itemMargin
            }
        }

        TextInput {
            id: searchInput
            parent: control.__multiple ? multipleSlot : singleSlot
            anchors.fill: parent
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: control.mirrored ? TextInput.AlignRight : TextInput.AlignLeft
            enabled: control.enabled
            visible: control.showSearch
            readOnly: !control.showSearch
            activeFocusOnTab: control.showSearch
            clip: true
            font: control.font
            color: control.__colors.text
            selectionColor: control.__t.colorPrimaryBorder
            selectedTextColor: control.__t.colorText
            onTextEdited: control.__onSearchEdited(text)
            Keys.onPressed: event => control.__handleKey(event)

            // Clicks on the input open the dropdown like clicks on the box.
            MouseArea {
                anchors.fill: parent
                enabled: control.enabled
                cursorShape: Qt.IBeamCursor
                onPressed: control.__boxPressed()
            }
        }
    }

    // ---- The dropdown ----------------------------------------------------------------

    FontMetrics {
        id: optionMetrics
        font.pixelSize: control.__t.fontSize
        font.weight: control.__t.fontWeightStrong
    }

    readonly property real __optionsWidth: {
        let w = 0
        for (const r of __rows)
            w = Math.max(w, optionMetrics.advanceWidth(r.label) + (r.grouped ? 2 : 1) * __t.controlPaddingHorizontal
                            + __t.controlPaddingHorizontal + (__multiple ? __t.fontSize + __t.paddingXS : 0))
        return Math.ceil(w) + 2 * __t.paddingXXS
    }

    // The dropdown (a Popup, like ComboBox.popup).
    readonly property T.Popup popup: SelectPopup {
        id: popup
        parent: control
        owner: control
        width: control.popupMatchSelectWidth === true ? control.width
             : typeof control.popupMatchSelectWidth === "number" ? Math.max(control.popupMatchSelectWidth, control.width)
             : Math.max(control.__optionsWidth, empty.visible ? empty.implicitWidth + 2 * control.__t.paddingXXS : 0)
        height: (control.__rows.length > 0 ? Math.min(list.contentHeight, control.listHeight)
                                            : emptyBox.implicitHeight) + topPadding + bottomPadding

        onClosed: {
            // Closed by Escape or a click outside.
            if (control.__popupHasContent)
                control.open = false
        }

        contentItem: Item {
            implicitWidth: list.implicitWidth
            implicitHeight: control.__rows.length > 0 ? list.contentHeight : emptyBox.implicitHeight

            ListView {
                id: list
                anchors.fill: parent
                visible: control.__rows.length > 0
                clip: true
                // An int model keeps the delegates (and the scroll position)
                // when the rows change without changing their number.
                model: control.__rows.length
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: 0

                T.ScrollBar.vertical: ScrollBar { }

                delegate: SelectOption {
                    id: option
                    required property int index
                    readonly property var row: control.__rows[index]
                                               || ({ kind: "group", label: "", grouped: false, disabled: true, create: false })
                    readonly property var previous: control.__rows[index - 1]
                    readonly property var next: control.__rows[index + 1]

                    width: ListView.view.width
                    token: control.__t
                    text: row.label
                    group: row.kind === "group"
                    grouped: row.grouped
                    selected: row.kind === "option" && !row.create && control.__isSelected(row.value)
                    active: control.__activeRow === index
                    showCheck: control.__multiple
                    enabled: row.kind === "option" && !row.disabled && !(control.__maxReached && !selected)
                    joinTop: selected && previous !== undefined && previous.kind === "option" && control.__isSelected(previous.value)
                    joinBottom: selected && next !== undefined && next.kind === "option" && control.__isSelected(next.value)

                    onHoveredChanged: {
                        if (hovered && enabled)
                            control.__activeRow = index
                    }
                    onClicked: control.__choose(row)
                }
            }

            // antd's simple Empty, or the notFoundContent text.
            Item {
                id: emptyBox
                visible: control.__rows.length === 0 && control.notFoundContent !== null
                width: parent.width
                implicitHeight: empty.implicitHeight + 2 * (control.__t.paddingXXS + 1 + control.__t.marginXS)

                Empty {
                    id: empty
                    x: control.__t.controlPaddingHorizontal
                    y: control.__t.paddingXXS + 1 + control.__t.marginXS
                    width: parent.width - 2 * control.__t.controlPaddingHorizontal
                    image: "simple"
                    imageHeight: Math.round(control.__t.controlHeightLG * 0.875)
                    description: typeof control.notFoundContent === "string" ? control.notFoundContent : qsTr("No data")
                }
            }
        }
    }
}
