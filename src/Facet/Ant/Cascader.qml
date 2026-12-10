// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Cascader: picks a path through nested options, one column per
// level.
//
//     Cascader {
//         placeholder: "Please select"
//         options: [
//             { value: "zhejiang", label: "Zhejiang", children: [
//                 { value: "hangzhou", label: "Hangzhou", children: [
//                     { value: "xihu", label: "West Lake" } ] } ] },
//             { value: "jiangsu", label: "Jiangsu", disabled: true }
//         ]
//         onChanged: (value, selectedOptions) => console.log(value)   // ["zhejiang", "hangzhou", "xihu"]
//     }
//     Cascader { expandTrigger: "hover"; ... }   // columns open on hover
//     Cascader { changeOnSelect: true; ... }     // any level can be the value
//     Cascader { showSearch: true; ... }         // type to search the paths
//
// options: { value, label, children, disabled }. value: the chosen path (an
// array of values). The box shows the labels joined by " / " (displayRender
// takes function(labels, selectedOptions) -> string). Keyboard: Up / Down
// within a column, Right / Enter opens the next one, Left goes back, Enter on
// a leaf chooses it. allowClear is on by default, like antd. Ant.variant,
// Ant.status and Ant.size work as on Select.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant
import "selectoptions.js" as Options

T.Control {
    id: control

    property var options: []
    property var value: []
    property string placeholder
    property bool allowClear: true
    // "click" or "hover".
    property string expandTrigger: "click"
    property bool changeOnSelect
    property var displayRender
    property bool showSearch
    property var notFoundContent
    property bool loading
    property string suffixIcon
    property bool open
    readonly property string searchValue: __search

    signal changed(var value, var selectedOptions)
    signal searched(string text)
    signal cleared()

    readonly property AntToken __t: Ant.token
    readonly property real __height: Ant.size === Ant.Small ? __t.controlHeightSM
                                   : Ant.size === Ant.Large ? __t.controlHeightLG : __t.controlHeight
    readonly property real __radius: Ant.variant === Ant.Underlined ? 0
                                   : Ant.size === Ant.Small ? __t.borderRadiusSM
                                   : Ant.size === Ant.Large ? __t.borderRadiusLG : __t.borderRadius
    readonly property real __paddingInline: Ant.size === Ant.Small ? __t.paddingXS : __t.paddingSM
    readonly property real __arrowGap: Math.max(Math.ceil(__t.fontSize * 1.25) - __t.fontSizeIcon, 0)

    property string __search: ""
    // Values of the open columns' active items; the last one has the keyboard.
    property var __activePath: []
    property int __activeResult: -1
    readonly property bool __hasFocus: activeFocus || searchInput.activeFocus
    readonly property bool __hovered: boxHover.hovered
    // Right-to-left by locale only: LayoutMirroring mirrors text alignment
    // and positioners by itself, so only flip them when it is not enabled.
    readonly property bool __flip: mirrored && !LayoutMirroring.enabled

    // ---- Paths --------------------------------------------------------------

    function __children(o) {
        return o !== null && typeof o === "object" ? Options.toArray(o.children) : []
    }

    // The options along a path of values (stops at the first unknown value).
    function __optionsAlong(path) {
        const found = []
        let list = Options.toArray(control.options)
        for (const v of Options.toArray(path)) {
            let next = null
            for (const o of list) {
                if (o !== null && typeof o === "object" && o.value === v) {
                    next = o
                    break
                }
            }
            if (!next)
                break
            found.push(next)
            list = control.__children(next)
        }
        return found
    }

    readonly property var __values: Options.toArray(value)
    readonly property var __selectedOptions: __optionsAlong(__values)
    readonly property bool __hasValue: __values.length > 0
    readonly property string __displayText: {
        if (!__hasValue)
            return ""
        const labels = __selectedOptions.map(o => (o.label !== undefined ? String(o.label) : String(o.value)))
        if (typeof displayRender === "function")
            return String(displayRender(labels, __selectedOptions))
        return labels.join(" / ")
    }

    // The open columns: the root options, then the children of each active item.
    readonly property var __columns: {
        const cols = [Options.toArray(options)]
        for (const o of __optionsAlong(__activePath)) {
            const kids = __children(o)
            if (kids.length === 0)
                break
            cols.push(kids)
        }
        return cols
    }

    function __rowsOf(list) {
        return list.map(o => ({
            label: o !== null && typeof o === "object" ? (o.label !== undefined ? String(o.label) : String(o.value)) : String(o),
            disabled: o !== null && typeof o === "object" && !!o.disabled,
            expandable: control.__children(o).length > 0
        }))
    }

    function __activeIndexIn(depth) {
        const v = control.__activePath[depth]
        const list = control.__columns[depth] || []
        for (let i = 0; i < list.length; ++i) {
            if (list[i] !== null && typeof list[i] === "object" && list[i].value === v)
                return i
        }
        return -1
    }

    // ---- Search: every path (every leaf path, or every path with
    // changeOnSelect) whose labels contain the text ---------------------------

    readonly property var __results: {
        if (!showSearch || __search.length === 0)
            return []
        const upper = __search.toUpperCase()
        const out = []
        const walk = (list, prefix, disabled) => {
            for (const o of list) {
                if (o === null || typeof o !== "object")
                    continue
                const path = prefix.concat([o])
                const kids = __children(o)
                const off = disabled || !!o.disabled
                if (kids.length === 0 || changeOnSelect) {
                    const labels = path.map(p => (p.label !== undefined ? String(p.label) : String(p.value)))
                    if (labels.some(l => l.toUpperCase().indexOf(upper) >= 0))
                        out.push({ path: path, labels: labels, disabled: off })
                }
                if (kids.length > 0)
                    walk(kids, path, off)
            }
        }
        walk(Options.toArray(options), [], false)
        return out.slice(0, 50)
    }

    function __escape(text) {
        return text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
    }

    // A result's labels with the search text in colorHighlight.
    function __highlight(labels) {
        const q = control.__search
        const color = control.__t.colorHighlight
        return labels.map(l => {
            const at = l.toUpperCase().indexOf(q.toUpperCase())
            if (q.length === 0 || at < 0)
                return control.__escape(l)
            return control.__escape(l.slice(0, at)) + "<font color=\"" + color + "\">"
                   + control.__escape(l.slice(at, at + q.length)) + "</font>" + control.__escape(l.slice(at + q.length))
        }).join(" / ")
    }

    readonly property var __resultRows: __results.map(r => ({ label: r.labels.join(" / "), highlight: __highlight(r.labels),
                                                               disabled: r.disabled, expandable: false }))
    readonly property bool __searching: showSearch && __search.length > 0

    // ---- Choosing -------------------------------------------------------------

    function __commit(path) {
        const opts = control.__optionsAlong(path)
        control.value = path
        control.changed(path, opts)
    }

    // An item of column `depth` was clicked (or chosen with the keyboard).
    function __activate(depth, index, byHover) {
        const list = control.__columns[depth] || []
        const o = list[index]
        if (o === undefined || o === null || (typeof o === "object" && o.disabled))
            return
        const path = control.__activePath.slice(0, depth)
        path.push(typeof o === "object" ? o.value : o)
        control.__activePath = path
        if (byHover)
            return
        if (control.__children(o).length === 0) {
            control.__commit(path)
            control.open = false
        } else if (control.changeOnSelect) {
            control.__commit(path)
        }
    }

    function __chooseResult(i) {
        const r = control.__results[i]
        if (!r || r.disabled)
            return
        control.__commit(r.path.map(o => o.value))
        control.__setSearch("")
        control.open = false
    }

    function __clear() {
        control.__setSearch("")
        control.__activePath = []
        control.value = []
        control.cleared()
        control.changed([], [])
    }

    function __setSearch(text) {
        if (searchInput.text !== text)
            searchInput.text = text
        control.__search = text
    }

    // ---- Keyboard ----------------------------------------------------------------

    function __enabledIndex(list, from, step) {
        const n = list.length
        let i = from
        for (let k = 0; k < n; ++k) {
            i = i < 0 ? (step > 0 ? 0 : n - 1) : (i + step + n) % n
            const o = list[i]
            if (o !== null && !(typeof o === "object" && o.disabled))
                return i
        }
        return -1
    }

    function __handleKey(event) {
        if (!control.enabled)
            return
        const forward = control.mirrored ? Qt.Key_Left : Qt.Key_Right
        const back = control.mirrored ? Qt.Key_Right : Qt.Key_Left
        if (!control.open) {
            if (event.key === Qt.Key_Down || event.key === Qt.Key_Up || event.key === Qt.Key_Return
                    || event.key === Qt.Key_Enter || (event.key === Qt.Key_Space && !control.showSearch)) {
                control.open = true
                event.accepted = true
            }
            return
        }
        if (control.__searching) {
            if (event.key === Qt.Key_Down || event.key === Qt.Key_Up) {
                const rows = control.__results.map(r => ({ disabled: r.disabled }))
                control.__activeResult = control.__enabledIndex(rows, control.__activeResult, event.key === Qt.Key_Down ? 1 : -1)
                event.accepted = true
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                control.__chooseResult(control.__activeResult)
                event.accepted = true
            } else if (event.key === Qt.Key_Escape) {
                control.open = false
                event.accepted = true
            }
            return
        }
        const depth = Math.max(0, control.__activePath.length - 1)
        const list = control.__columns[depth] || []
        const current = control.__activeIndexIn(depth)
        switch (event.key) {
        case Qt.Key_Up:
        case Qt.Key_Down: {
            const i = control.__enabledIndex(list, current, event.key === Qt.Key_Down ? 1 : -1)
            if (i >= 0)
                control.__activate(depth, i, true)
            event.accepted = true
            break
        }
        case Qt.Key_Return:
        case Qt.Key_Enter:
        case Qt.Key_Space:
            if (event.key === Qt.Key_Space && control.showSearch)
                break
            if (current >= 0) {
                const o = list[current]
                if (control.__children(o).length > 0) {
                    if (control.changeOnSelect)
                        control.__commit(control.__activePath.slice(0, depth + 1))
                    const next = control.__enabledIndex(control.__children(o), -1, 1)
                    if (next >= 0)
                        control.__activate(depth + 1, next, true)
                } else {
                    control.__activate(depth, current, false)
                }
            }
            event.accepted = true
            break
        default:
            if (event.key === forward && current >= 0) {
                const kids = control.__children(list[current])
                const next = control.__enabledIndex(kids, -1, 1)
                if (next >= 0)
                    control.__activate(depth + 1, next, true)
                event.accepted = true
            } else if (event.key === back && control.__activePath.length > 1) {
                control.__activePath = control.__activePath.slice(0, depth)
                event.accepted = true
            } else if (event.key === Qt.Key_Escape) {
                control.open = false
                event.accepted = true
            } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                control.open = false
            }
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
        if (!control.open)
            control.open = true
        else if (!control.showSearch)
            control.open = false
    }

    // ---- Opening and closing ---------------------------------------------------------

    readonly property bool __popupHasContent: !__searching || __results.length > 0 || notFoundContent !== null

    function __syncPopup() {
        if (control.open && control.enabled && control.__popupHasContent) {
            if (!dropdown.visible)
                dropdown.open()
        } else if (dropdown.visible) {
            dropdown.close()
        }
    }

    onOpenChanged: {
        if (open)
            __activePath = __values.slice()
        else
            __setSearch("")
        __syncPopup()
    }
    // `open: true` may be set before `options` and `value` during creation.
    Component.onCompleted: {
        if (open)
            __activePath = __values.slice()
        __syncPopup()
    }
    on__PopupHasContentChanged: __syncPopup()
    on__ResultsChanged: __activeResult = __enabledIndex(__results.map(r => ({ disabled: r.disabled })), -1, 1)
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

    // ---- Look ----------------------------------------------------------------------

    readonly property InputColors __colors: InputColors {
        token: control.__t
        variant: control.Ant.variant
        status: control.Ant.status
        hovered: control.__hovered
        focused: control.__hasFocus || control.open
        enabled: control.enabled
    }

    readonly property bool __clearVisible: allowClear && enabled && (__hasValue || __search.length > 0)
                                           && (__hovered || __hasFocus)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: __paddingInline + (mirrored ? __t.fontSizeIcon + __arrowGap : 0)
    rightPadding: __paddingInline + (mirrored ? 0 : __t.fontSizeIcon + __arrowGap)
    topPadding: 0
    bottomPadding: 0

    font.pixelSize: Ant.size === Ant.Large ? __t.fontSizeLG : __t.fontSize
    hoverEnabled: true
    focusPolicy: showSearch ? Qt.NoFocus : Qt.StrongFocus

    Accessible.role: Accessible.ComboBox
    Accessible.name: __hasValue ? __displayText : placeholder
    Accessible.focusable: true

    HoverHandler {
        id: boxHover
        enabled: control.enabled
        cursorShape: !control.enabled ? Qt.ForbiddenCursor : control.showSearch ? Qt.IBeamCursor : Qt.PointingHandCursor
    }

    background: InputBackground {
        // antd's Cascader controlWidth.
        implicitWidth: 184
        implicitHeight: control.__height
        colors: control.__colors
        radius: control.__radius
        duration: control.__t.motionDurationSlow
    }

    // Presses on the box toggle the dropdown (see Select for the stacking).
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
        implicitWidth: valueText.implicitWidth
        implicitHeight: valueText.implicitHeight

        Text {
            id: valueText
            visible: control.__hasValue
            width: parent.width
            height: parent.height
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: control.__flip ? Text.AlignRight : Text.AlignLeft
            elide: Text.ElideRight
            text: control.__displayText
            font: control.font
            color: control.__colors.text
            opacity: control.__search.length > 0 ? 0 : control.open ? 0.25 : 1

            Behavior on opacity {
                NumberAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
            }
        }

        Text {
            visible: !control.__hasValue && control.__search.length === 0 && control.placeholder.length > 0
            width: parent.width
            height: parent.height
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: control.__flip ? Text.AlignRight : Text.AlignLeft
            elide: Text.ElideRight
            text: control.placeholder
            font: control.font
            color: control.__t.colorTextPlaceholder
        }

        TextInput {
            id: searchInput
            anchors.fill: parent
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: control.__flip ? TextInput.AlignRight : TextInput.AlignLeft
            enabled: control.enabled
            visible: control.showSearch
            readOnly: !control.showSearch
            activeFocusOnTab: control.showSearch
            clip: true
            font: control.font
            color: control.__colors.text
            selectionColor: control.__t.colorPrimaryBorder
            selectedTextColor: control.__t.colorText
            onTextEdited: {
                control.__search = text
                control.searched(text)
                control.open = true
            }
            Keys.onPressed: event => control.__handleKey(event)

            MouseArea {
                anchors.fill: parent
                enabled: control.enabled
                cursorShape: Qt.IBeamCursor
                onPressed: control.__boxPressed()
            }
        }
    }

    // ---- The dropdown -----------------------------------------------------------------

    // The dropdown (a Popup, like ComboBox.popup).
    readonly property T.Popup popup: SelectPopup {
        id: dropdown
        parent: control
        owner: control
        // The columns carry their own padding.
        padding: 0
        x: control.mirrored ? control.width - width : 0
        width: contentItem.implicitWidth
        height: contentItem.implicitHeight

        onClosed: {
            if (control.__popupHasContent)
                control.open = false
        }

        contentItem: Item {
            // The dropdown follows the cascader's direction: the columns run
            // right to left when it is mirrored.
            LayoutMirroring.enabled: control.mirrored
            LayoutMirroring.childrenInherit: true
            implicitWidth: control.__searching ? (control.__results.length > 0 ? results.implicitWidth : Math.max(control.width, emptyBox.implicitWidth))
                                               : columnRow.implicitWidth
            implicitHeight: control.__searching && control.__results.length === 0 ? emptyBox.implicitHeight : 180

            Row {
                id: columnRow
                visible: !control.__searching

                Repeater {
                    model: control.__columns.length

                    delegate: CascaderColumn {
                        id: column
                        required property int index

                        token: control.__t
                        mirrored: control.mirrored
                        items: control.__rowsOf(control.__columns[index] || [])
                        activeIndex: control.__activeIndexIn(index)
                        last: index === control.__columns.length - 1
                        onItemClicked: i => control.__activate(column.index, i, false)
                        onItemHovered: i => {
                            const list = control.__columns[column.index] || []
                            if (control.expandTrigger === "hover" && control.__children(list[i]).length > 0)
                                control.__activate(column.index, i, true)
                        }
                        onActiveIndexChanged: column.positionAt(column.activeIndex)
                    }
                }
            }

            CascaderColumn {
                id: results
                visible: control.__searching && control.__results.length > 0
                token: control.__t
                mirrored: control.mirrored
                minimumWidth: control.width
                last: true
                items: control.__resultRows
                activeIndex: control.__activeResult
                onItemClicked: i => control.__chooseResult(i)
                onItemHovered: i => { control.__activeResult = i }
                onActiveIndexChanged: results.positionAt(results.activeIndex)
            }

            Item {
                id: emptyBox
                visible: control.__searching && control.__results.length === 0 && control.notFoundContent !== null
                width: parent.width
                implicitWidth: empty.implicitWidth + 2 * control.__t.controlPaddingHorizontal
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
