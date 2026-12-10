// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint MultiSelect (@blueprintjs/select, spec section 39): a TagInput
// of the selected items with a popover list to pick more; picked items show
// a tick, and picking one again removes it.
//
//     MultiSelect {
//         items: films; textRole: "title"; labelRole: "year"
//         placeholderText: "Search films…"
//         showClearButton: true
//         onItemSelected: (item, index) => console.log("added", item.title)
//         onItemRemoved: (item, index) => console.log("removed", item.title)
//     }
//
// The list opens when the field gets focus (with openOnKeyDown, once you
// type). Up / Down move the active row, Enter toggles it, Escape closes;
// Backspace removes the last tag like in TagInput, and pasting
// comma-separated text picks the items with those texts. selectedItems
// holds the picks; tagRenderer(item) gives a tag's text (default: the
// item's text). Items, filtering, `delegate` and createNewItemFromQuery
// work as in Select.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Facet.Blueprint

Item {
    id: control

    // --- Items (as in Select) ----------------------------------------------------
    property var items: []
    property string textRole
    property string labelRole
    property string iconRole
    property string disabledRole: "disabled"
    property var itemPredicate: null
    property var itemListPredicate: null
    property var itemDisabled: null
    property var itemsEqual: null
    property var createNewItemFromQuery: null
    property string createNewItemPosition: "last"
    property string noResultsText: qsTr("No results.")
    property Component delegate: null

    // --- Selection -------------------------------------------------------------
    property var selectedItems: []
    // function (item) => string: the text of an item's tag.
    property var tagRenderer: null
    property alias activeItem: queries.activeItem
    // The text typed in the field, which filters the list.
    property alias query: tags.inputText
    readonly property alias filteredItems: queries.filteredItems
    readonly property alias activeIndex: queries.activeIndex
    property alias resetOnQuery: queries.resetOnQuery
    property bool resetOnSelect
    property bool openOnKeyDown
    property bool matchTargetWidth
    // A cross button that clears the selection (Blueprint shows it when
    // `onClear` is given).
    property bool showClearButton

    // --- The tag input -----------------------------------------------------------
    property string placeholderText: qsTr("Search...")
    property alias leftIcon: tags.leftIcon
    property alias tagIntent: tags.tagIntent
    property alias tagMinimal: tags.tagMinimal
    property alias tagRound: tags.tagRound
    property alias tagProps: tags.tagProps
    // Stretch in a layout (Blueprint's `fill`).
    property bool fill
    readonly property alias tagInput: tags

    readonly property alias popup: multiPopup
    readonly property bool isOpen: multiPopup.visible

    // index: the item's index in `items` (-1 for a created item).
    signal itemSelected(var item, int index)
    // index: where the item was in selectedItems.
    signal itemRemoved(var item, int index)
    signal cleared()

    function open() {
        if (enabled)
            multiPopup.open()
    }
    function close() {
        multiPopup.close()
    }
    // Picks (or unpicks) the item on a row of the list, as a click does.
    function selectRow(row: int): bool {
        return queries.selectRow(row)
    }
    function isItemSelected(item: var): bool {
        return queries.indexIn(selectedItems, item) >= 0
    }
    function clear() {
        if (selectedItems.length === 0)
            return
        selectedItems = []
        cleared()
    }

    function __tagText(item: var): string {
        return typeof tagRenderer === "function" ? String(tagRenderer(item)) : queries.textOf(item)
    }
    function __removeAt(at: int) {
        if (at < 0 || at >= selectedItems.length)
            return
        const item = selectedItems[at]
        const next = selectedItems.slice()
        next.splice(at, 1)
        selectedItems = next
        itemRemoved(item, at)
    }
    function __toggle(item: var, index: int) {
        const at = queries.indexIn(selectedItems, item)
        if (at >= 0) {
            __removeAt(at)
        } else {
            selectedItems = selectedItems.concat([item])
            itemSelected(item, index)
        }
        if (resetOnSelect)
            tags.inputText = ""
        tags.inputItem.forceActiveFocus()
    }
    // Pasted values pick the items with that text (or create them); the
    // rest stays in the field (Blueprint's QueryList.handlePaste).
    function __paste(values: var) {
        const rest = []
        for (const value of values) {
            const match = queries.itemForText(value)
            if (match) {
                if (!isItemSelected(match.item)) {
                    selectedItems = selectedItems.concat([match.item])
                    itemSelected(match.item, match.index)
                }
            } else if (typeof createNewItemFromQuery === "function") {
                const created = createNewItemFromQuery(value)
                for (const item of Array.isArray(created) ? created : [created]) {
                    if (item !== undefined && item !== null && !isItemSelected(item)) {
                        selectedItems = selectedItems.concat([item])
                        itemSelected(item, -1)
                    }
                }
            } else {
                rest.push(value)
            }
        }
        tags.inputText = rest.join(", ")
    }
    function __keys(event: var) {
        const key = event.key
        if (key === Qt.Key_Escape) {
            if (multiPopup.visible) {
                close()
                event.accepted = true
            }
            return
        }
        if (key === Qt.Key_Tab || key === Qt.Key_Backtab) {
            close()
            return
        }
        if (key === Qt.Key_Down || key === Qt.Key_Up) {
            if (multiPopup.visible)
                queries.moveActive(key === Qt.Key_Down ? 1 : -1)
            else
                open()
            event.accepted = true
        } else if (key === Qt.Key_Return || key === Qt.Key_Enter) {
            if (multiPopup.visible)
                queries.selectActive()
            else
                open()
            event.accepted = true
        } else if (openOnKeyDown && !multiPopup.visible && key !== Qt.Key_Backspace
                   && key !== Qt.Key_Left && key !== Qt.Key_Right && key !== Qt.Key_Delete) {
            open()
        }
    }

    Layout.fillWidth: fill
    implicitWidth: tags.implicitWidth
    implicitHeight: tags.implicitHeight
    Accessible.role: Accessible.ComboBox

    onActiveFocusChanged: {
        if (activeFocus)
            tags.inputItem.forceActiveFocus()
    }

    SelectQueryList {
        id: queries
        items: control.items
        query: tags.inputText
        textRole: control.textRole
        labelRole: control.labelRole
        iconRole: control.iconRole
        disabledRole: control.disabledRole
        itemPredicate: control.itemPredicate
        itemListPredicate: control.itemListPredicate
        itemDisabled: control.itemDisabled
        itemsEqual: control.itemsEqual
        createNewItemFromQuery: control.createNewItemFromQuery
        createNewItemPosition: control.createNewItemPosition
        onItemSelected: (item, index) => control.__toggle(item, index)
    }

    TagInput {
        id: tags

        anchors.fill: parent
        enabled: control.enabled
        __controlled: true
        values: control.selectedItems.map(item => control.__tagText(item))
        placeholderText: control.placeholderText
        rightElement: Button {
            icon.name: "cross"
            visible: control.showClearButton && control.selectedItems.length > 0
            focusPolicy: Qt.NoFocus
            Accessible.name: qsTr("Clear selected items")
            onClicked: control.clear()
        }

        onRemoved: (value, index) => control.__removeAt(index)
        onAdded: (values, method) => {
            if (method === "paste")
                control.__paste(values)
        }
        onInputKeyPressed: event => control.__keys(event)
        onInputTextChanged: {
            if (inputText.length > 0 && inputFocused && !multiPopup.visible)
                control.open()
        }
        onInputFocusedChanged: {
            if (inputFocused && !control.openOnKeyDown)
                control.open()
            else if (!inputFocused)
                control.close()
        }
    }

    SelectPopup {
        id: multiPopup

        // The field keeps the focus; Escape and Tab are handled in __keys.
        closePolicy: T.Popup.CloseOnPressOutsideParent
        alignRight: tags.mirrored
        width: control.matchTargetWidth ? control.width
             : Math.max(180, Math.min(400, menu.implicitWidth + leftPadding + rightPadding))
        // Blueprint's multi-select menu keeps its own 4px padding inside the
        // popover's: rows sit 8px from the top and bottom.
        topPadding: 8
        bottomPadding: 8

        onOpened: menu.positionActive()

        contentItem: SelectMenu {
            id: menu
            queryList: queries
            itemDelegate: control.delegate
            isSelected: item => control.isItemSelected(item)
            noResultsText: control.noResultsText
            maxHeight: 292
        }
    }
}
