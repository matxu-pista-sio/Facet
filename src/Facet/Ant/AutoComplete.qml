// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design AutoComplete: an Input that suggests values while typing.
//
//     AutoComplete {
//         placeholderText: "input here"
//         options: ["Burns Bay Road", "Downing Street", "Wall Street"]
//         onSelected: (value, option) => console.log(value)
//     }
//     AutoComplete {
//         filterOption: false                  // the app supplies the options
//         onSearched: text => options = text.length ? [text, text + text, text + text + text] : []
//     }
//
// options: like Select's (strings, { value, label, disabled } objects,
// groups { label, options }). While typing, options are filtered like
// antd's (filterOption true: the value contains the text, ignoring case;
// false: show all; or a function(input, option) -> bool) and the first one
// is active; Up / Down move, Enter or a click puts the option's value in the
// field. backfill copies the active option into the field while moving.
// The dropdown hides when nothing matches unless notFoundContent is set (a
// string, or undefined for antd's empty state). Input's extras (allowClear,
// prefix, ...) and Ant.variant / Ant.status / Ant.size work as on Input.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant
import "selectoptions.js" as Options

Input {
    id: control

    property var options: []
    // true (antd's filter), false (show all) or function(input, option) -> bool.
    property var filterOption: true
    property string optionFilterProp
    property bool backfill
    property bool defaultActiveFirstOption: true
    property var notFoundContent: null
    property bool open
    property real listHeight: 256
    // true: as wide as the input; a number: that width (at least the input's).
    property var popupMatchSelectWidth: true

    // The user typed: `text` is the new value (antd onSearch).
    signal searched(string text)
    // An option was chosen (antd onSelect).
    signal selected(var value, var option)
    // The value changed by typing, choosing or clearing (antd onChange).
    signal changed(string value)

    property string __query: ""
    property int __activeRow: -1

    readonly property var __rows: Options.buildRows(options, __query, filterOption, optionFilterProp, [], false)
    readonly property bool __popupHasContent: __rows.length > 0 || notFoundContent !== null

    function __rowEnabled(i) {
        const r = control.__rows[i]
        return r !== undefined && r.kind === "option" && !r.disabled
    }

    function __firstEnabled() {
        for (let i = 0; i < control.__rows.length; ++i) {
            if (control.__rowEnabled(i))
                return i
        }
        return -1
    }

    function __setActive(i, fill) {
        control.__activeRow = i
        if (i >= 0 && list.count > i)
            list.positionViewAtIndex(i, ListView.Contain)
        if (fill && control.backfill && i >= 0)
            control.text = String(control.__rows[i].value)
    }

    function __moveActive(step) {
        const n = control.__rows.length
        let i = control.__activeRow
        for (let k = 0; k < n; ++k) {
            i = i < 0 ? (step > 0 ? 0 : n - 1) : (i + step + n) % n
            if (control.__rowEnabled(i)) {
                control.__setActive(i, true)
                return
            }
        }
    }

    function __choose(row) {
        if (!row || row.kind !== "option" || row.disabled)
            return
        control.text = String(row.value)
        control.__query = control.text
        control.open = false
        control.selected(row.value, row.raw)
        control.changed(control.text)
    }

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
            __setActive(defaultActiveFirstOption ? __firstEnabled() : -1, false)
        __syncPopup()
    }
    on__PopupHasContentChanged: __syncPopup()
    on__RowsChanged: {
        if (__activeRow >= __rows.length || !__rowEnabled(__activeRow))
            __activeRow = defaultActiveFirstOption ? __firstEnabled() : -1
    }
    onActiveFocusChanged: {
        if (!activeFocus)
            open = false
    }
    onEnabledChanged: {
        if (!enabled)
            open = false
    }

    onTextEdited: {
        __query = text
        searched(text)
        changed(text)
        __setActive(defaultActiveFirstOption ? __firstEnabled() : -1, false)
        open = true
    }
    onPressed: {
        if (!open)
            open = true
    }
    onCleared: {
        __query = ""
        changed("")
    }

    Keys.onPressed: event => {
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
            if (control.open && control.__rowEnabled(control.__activeRow)) {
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
        }
    }

    // The dropdown (a Popup, like ComboBox.popup).
    readonly property T.Popup popup: SelectPopup {
        id: dropdown
        parent: control
        owner: control
        width: typeof control.popupMatchSelectWidth === "number" ? Math.max(control.popupMatchSelectWidth, control.width)
                                                                 : control.width
        height: (control.__rows.length > 0 ? Math.min(list.contentHeight, control.listHeight)
                                            : emptyBox.implicitHeight) + topPadding + bottomPadding

        onClosed: {
            if (control.__popupHasContent)
                control.open = false
        }

        contentItem: Item {
            // The dropdown follows the input's direction.
            LayoutMirroring.enabled: control.LayoutMirroring.enabled
            LayoutMirroring.childrenInherit: true
            implicitHeight: control.__rows.length > 0 ? list.contentHeight : emptyBox.implicitHeight

            ListView {
                id: list
                anchors.fill: parent
                visible: control.__rows.length > 0
                clip: true
                model: control.__rows.length
                boundsBehavior: Flickable.StopAtBounds

                T.ScrollBar.vertical: ScrollBar { }

                delegate: SelectOption {
                    required property int index
                    readonly property var row: control.__rows[index]
                                               || ({ kind: "group", label: "", grouped: false, disabled: true })

                    width: ListView.view.width
                    token: control.__t
                    text: row.label
                    group: row.kind === "group"
                    grouped: row.grouped
                    active: control.__activeRow === index
                    enabled: row.kind === "option" && !row.disabled

                    onHoveredChanged: {
                        if (hovered && enabled)
                            control.__activeRow = index
                    }
                    onClicked: control.__choose(row)
                }
            }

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
