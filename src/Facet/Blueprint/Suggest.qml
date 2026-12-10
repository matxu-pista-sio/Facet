// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Suggest (@blueprintjs/select, spec section 39): an InputGroup
// that lists matching items in a popover as you type; picking one puts its
// text in the field.
//
//     Suggest {
//         items: films; textRole: "title"; labelRole: "year"
//         placeholderText: "Search films…"
//         onItemSelected: (item, index) => console.log(item.title)
//     }
//     Suggest { items: ["Apple", "Banana"]; openOnKeyDown: true; leftIcon: "search" }
//
// The list opens when the field gets focus (with openOnKeyDown, on the first
// key). Up / Down move the active row, Enter picks it, Escape closes and puts
// the selected item's text back. inputValueRenderer(item) gives the text
// shown for the selected item (default: its text). Items, filtering,
// `delegate` and createNewItemFromQuery work as in Select.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Facet.Blueprint

InputGroup {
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
    property var selectedItem: null
    readonly property int currentIndex: queries.indexIn(items, selectedItem)
    property alias activeItem: queries.activeItem
    property alias query: queries.query
    readonly property alias filteredItems: queries.filteredItems
    readonly property alias activeIndex: queries.activeIndex
    property alias resetOnQuery: queries.resetOnQuery
    // function (item) => string: the field's text for the selected item.
    property var inputValueRenderer: null
    property bool closeOnSelect: true
    property bool openOnKeyDown
    property bool resetOnClose
    property bool resetOnSelect
    property bool matchTargetWidth
    // Stretch in a layout (Blueprint's `fill`).
    property bool fill

    readonly property alias popup: suggestPopup
    readonly property bool isOpen: suggestPopup.visible

    signal itemSelected(var item, int index)

    function open() {
        if (enabled)
            suggestPopup.open()
    }
    function close() {
        suggestPopup.close()
    }
    // Picks the item on a row of the list, as a click does.
    function selectRow(row: int): bool {
        return queries.selectRow(row)
    }

    readonly property bool __hasSelection: selectedItem !== null && selectedItem !== undefined
    function __render(item: var): string {
        return typeof inputValueRenderer === "function" ? String(inputValueRenderer(item)) : queries.textOf(item)
    }
    // The text shown while the list is closed: the selected item, else the query.
    function __restoreText() {
        text = __hasSelection ? __render(selectedItem) : (resetOnClose ? "" : queries.query)
    }
    function __select(item: var, index: int) {
        selectedItem = item
        text = __render(item)
        if (resetOnSelect)
            queries.resetQuery()
        if (closeOnSelect)
            suggestPopup.close()
        else
            selectAll()
        itemSelected(item, index)
    }

    Layout.fillWidth: fill
    placeholderText: qsTr("Search...")
    Accessible.role: Accessible.ComboBox

    Component.onCompleted: {
        if (__hasSelection) {
            text = __render(selectedItem)
            queries.setActiveItem(selectedItem)
        }
    }
    onSelectedItemChanged: {
        if (!activeFocus)
            __restoreText()
    }
    onActiveFocusChanged: {
        if (activeFocus) {
            // After the click that gave focus has placed the cursor.
            Qt.callLater(selectAll)
            if (!openOnKeyDown)
                open()
        } else {
            close()
            __restoreText()
        }
    }
    // A click reopens the list closed with Escape (focus stays in the field).
    onPressed: {
        if (!openOnKeyDown && !suggestPopup.visible)
            open()
    }
    onTextEdited: {
        queries.query = text
        if (!suggestPopup.visible)
            open()
    }

    Keys.onPressed: event => {
        const key = event.key
        if (key === Qt.Key_Escape) {
            if (suggestPopup.visible) {
                close()
                __restoreText()
                selectAll()
                event.accepted = true
            }
            return
        }
        if (key === Qt.Key_Tab || key === Qt.Key_Backtab) {
            close()
            return
        }
        if (!suggestPopup.visible) {
            if (key === Qt.Key_Down || key === Qt.Key_Up
                    || (openOnKeyDown && key !== Qt.Key_Backspace && key !== Qt.Key_Left && key !== Qt.Key_Right)) {
                open()
                if (key === Qt.Key_Down || key === Qt.Key_Up)
                    event.accepted = true
            }
            return
        }
        if (key === Qt.Key_Down || key === Qt.Key_Up) {
            queries.moveActive(key === Qt.Key_Down ? 1 : -1)
            event.accepted = true
        } else if (key === Qt.Key_Return || key === Qt.Key_Enter) {
            queries.selectActive()
            event.accepted = true
        }
    }

    SelectQueryList {
        id: queries
        items: control.items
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
        onItemSelected: (item, index) => control.__select(item, index)
    }

    SelectPopup {
        id: suggestPopup

        // The field keeps the focus; Escape and Tab are handled above.
        closePolicy: T.Popup.CloseOnPressOutsideParent
        alignRight: control.LayoutMirroring.enabled
        width: control.matchTargetWidth ? control.width
             : Math.max(180, Math.min(400, menu.implicitWidth + leftPadding + rightPadding))

        onAboutToShow: {
            if (control.resetOnClose)
                queries.resetQuery()
            // Opened on a shown selection: list everything, starting there.
            if (control.__hasSelection && control.text === control.__render(control.selectedItem)) {
                if (queries.query.length > 0)
                    queries.query = ""
                // Typing replaces the shown selection.
                Qt.callLater(control.selectAll)
                const selected = queries.indexIn(queries.filteredItems, control.selectedItem)
                if (selected >= 0)
                    queries.setActiveItem(queries.filteredItems[selected])
            }
        }
        onOpened: menu.positionActive()

        contentItem: SelectMenu {
            id: menu
            queryList: queries
            itemDelegate: control.delegate
            isSelected: item => control.__hasSelection && queries.equal(item, control.selectedItem)
            noResultsText: control.noResultsText
            // Blueprint's 300px includes the menu's 4px paddings.
            maxHeight: 292
        }
    }
}
