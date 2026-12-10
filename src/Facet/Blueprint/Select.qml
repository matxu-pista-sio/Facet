// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Select (@blueprintjs/select, spec section 39): a button that
// opens a popover with a filter field and the list of items to pick from.
//
//     Select {
//         items: ["Apple", "Banana", "Cherry"]
//         onItemSelected: (item, index) => console.log(item)
//     }
//     Select {
//         items: films; textRole: "title"; labelRole: "year"
//         placeholderText: "Choose a film…"
//         createNewItemFromQuery: query => ({ title: query, year: 2026 })
//     }
//     Select {                                    // any item can open it
//         items: colors
//         target: Button { icon.name: "tint"; text: "Color" }
//     }
//
// Items are a JS array of strings or objects: the text comes from textRole
// (or a "text", "label", "title" or "name" key), labelRole adds Blueprint's
// muted label on the right, iconRole an icon, and items whose disabledRole
// ("disabled") is true cannot be picked. Typing filters the list with a
// case-insensitive match (itemPredicate(query, item, index, exactMatch) or
// itemListPredicate(query, items) replace it). Up / Down move the active
// row, Enter picks it, Escape closes. selectedItem is the picked item and
// shows a tick; assign it to preselect one.
//
// `delegate` replaces the rows (Blueprint's itemRenderer). It gets `index`;
// the item is filteredItems[index], activeIndex === index marks the
// keyboard row, and a click should call selectRow(index):
//
//     Select {
//         id: fruits
//         items: ["Apple", "Banana"]
//         delegate: ItemDelegate {
//             required property int index
//             text: fruits.filteredItems[index]
//             highlighted: fruits.activeIndex === index
//             onClicked: fruits.selectRow(index)
//         }
//     }
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Facet.Blueprint

Item {
    id: control

    // --- Items ---------------------------------------------------------------
    property var items: []
    property string textRole
    property string labelRole
    property string iconRole
    property string disabledRole: "disabled"
    property var itemPredicate: null
    property var itemListPredicate: null
    // function (item, index) => bool, instead of disabledRole.
    property var itemDisabled: null
    // function (a, b) => bool, or a role name: how items are compared.
    property var itemsEqual: null
    // function (query) => item: adds a "Create" row that picks a new item.
    property var createNewItemFromQuery: null
    property string createNewItemPosition: "last"
    property string noResultsText: qsTr("No results.")
    property Component delegate: null

    // --- Selection -------------------------------------------------------------
    property var selectedItem: null
    readonly property int currentIndex: queries.indexIn(items, selectedItem)
    property alias activeItem: queries.activeItem
    property alias query: queries.query
    // The items that pass the filter, in list order, and the keyboard row.
    readonly property alias filteredItems: queries.filteredItems
    readonly property alias activeIndex: queries.activeIndex
    property bool filterable: true
    property bool resetOnClose
    property bool resetOnSelect
    property alias resetOnQuery: queries.resetOnQuery
    property bool matchTargetWidth

    // --- The default target button ---------------------------------------------
    property string placeholderText: qsTr("(No selection)")
    property string filterPlaceholderText: qsTr("Filter...")
    property string displayText: selectedItem !== null && selectedItem !== undefined
                                 ? queries.textOf(selectedItem) : placeholderText
    property string iconName
    property string rightIcon: "caret-down"
    // Stretch in a layout (Blueprint's `fill`): text left, caret right.
    property bool fill
    // Any item that opens the list instead of the default button; buttons
    // open it when clicked, other items when tapped.
    property Item target: null

    readonly property alias popup: selectPopup
    readonly property bool isOpen: selectPopup.visible
    readonly property Item __target: target ? target : defaultButton

    signal itemSelected(var item, int index)

    function open() {
        if (enabled)
            selectPopup.open()
    }
    function close() {
        selectPopup.close()
    }
    // Picks the item on a row of the list, as a click does.
    function selectRow(row: int): bool {
        return queries.selectRow(row)
    }
    function toggle() {
        if (selectPopup.visible)
            selectPopup.close()
        else
            open()
    }

    function __select(item: var, index: int) {
        selectedItem = item
        selectPopup.close()
        if (resetOnSelect)
            queries.resetQuery()
        __target.forceActiveFocus()
        itemSelected(item, index)
    }
    function __keys(event: var) {
        const key = event.key
        if (key === Qt.Key_Down || key === Qt.Key_Up)
            queries.moveActive(key === Qt.Key_Down ? 1 : -1)
        else if ((key === Qt.Key_Home || key === Qt.Key_End) && !filterable)
            queries.moveActiveToEdge(key === Qt.Key_End)
        else if (key === Qt.Key_Return || key === Qt.Key_Enter)
            queries.selectActive()
        else if (key === Qt.Key_Escape) {
            selectPopup.close()
            __target.forceActiveFocus()
        } else {
            return
        }
        event.accepted = true
    }

    Layout.fillWidth: fill
    implicitWidth: __target.implicitWidth
    implicitHeight: __target.implicitHeight

    onTargetChanged: {
        if (target) {
            target.parent = control
            target.anchors.fill = control
        }
    }
    Connections {
        target: control.target
        ignoreUnknownSignals: true
        function onClicked() { control.toggle() }
    }
    TapHandler {
        enabled: control.target !== null && !(control.target instanceof T.AbstractButton)
        onTapped: control.toggle()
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
        filterable: control.filterable
        onItemSelected: (item, index) => control.__select(item, index)
    }

    Button {
        id: defaultButton

        visible: control.target === null
        width: control.width
        height: control.height
        text: control.displayText
        icon.name: control.iconName
        focusPolicy: Qt.StrongFocus
        Accessible.role: Accessible.ComboBox
        onClicked: control.toggle()
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Down || event.key === Qt.Key_Up) {
                control.open()
                event.accepted = true
            }
        }

        // [icon] [text] [caret]: the text takes the room left over, so a
        // stretched Select keeps its caret at the right edge.
        contentItem: Item {
            id: buttonContent

            readonly property bool hasIcon: control.iconName.length > 0 && BlueprintIcons.contains(control.iconName)
            readonly property bool hasCaret: control.rightIcon.length > 0
            readonly property real start: hasIcon ? Tokens.iconSize + defaultButton.spacing : 0
            readonly property real end: hasCaret ? Tokens.iconSize + defaultButton.spacing : 0

            implicitWidth: start + buttonLabel.implicitWidth + end
            implicitHeight: Math.max(Tokens.iconSize, buttonLabel.implicitHeight)

            Icon {
                visible: buttonContent.hasIcon
                name: control.iconName
                x: defaultButton.mirrored ? buttonContent.width - width : 0
                y: (buttonContent.height - height) / 2
                color: defaultButton.__colors.icon
            }
            Text {
                id: buttonLabel
                x: defaultButton.mirrored ? buttonContent.end : buttonContent.start
                width: Math.max(0, buttonContent.width - buttonContent.start - buttonContent.end)
                height: buttonContent.height
                text: control.displayText
                font: defaultButton.font
                color: defaultButton.__colors.text
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: defaultButton.mirrored ? Text.AlignRight : Text.AlignLeft
            }
            Icon {
                visible: buttonContent.hasCaret
                name: control.rightIcon
                x: defaultButton.mirrored ? 0 : buttonContent.width - width
                y: (buttonContent.height - height) / 2
                color: defaultButton.__colors.icon
            }
        }
    }

    SelectPopup {
        id: selectPopup

        focus: true
        alignRight: defaultButton.mirrored
        // Escape is handled by __keys, which also gives focus back.
        closePolicy: T.Popup.CloseOnPressOutsideParent
        width: control.matchTargetWidth ? control.width
             : Math.max(control.filterable ? 249 : 180,
                        Math.min(400, menu.implicitWidth + leftPadding + rightPadding))

        onAboutToShow: {
            if (control.resetOnClose)
                queries.resetQuery()
            // Reopen on the selected item.
            const selected = queries.indexIn(queries.filteredItems, control.selectedItem)
            if (selected >= 0)
                queries.setActiveItem(queries.filteredItems[selected])
        }
        onOpened: {
            if (control.filterable)
                filterInput.forceActiveFocus()
            menu.positionActive()
        }

        contentItem: ColumnLayout {
            spacing: 4
            focus: !control.filterable
            Keys.onPressed: event => control.__keys(event)

            InputGroup {
                id: filterInput
                visible: control.filterable
                focus: control.filterable
                Layout.fillWidth: true
                leftIcon: "search"
                placeholderText: control.filterPlaceholderText
                text: queries.query
                onTextEdited: queries.query = text
                rightElement: Button {
                    icon.name: "cross"
                    visible: queries.query.length > 0
                    focusPolicy: Qt.NoFocus
                    Accessible.name: qsTr("Clear filter query")
                    onClicked: queries.query = ""
                }
            }
            SelectMenu {
                id: menu
                Layout.fillWidth: true
                Layout.preferredHeight: implicitHeight
                queryList: queries
                itemDelegate: control.delegate
                isSelected: item => control.selectedItem !== null && control.selectedItem !== undefined
                                    && queries.equal(item, control.selectedItem)
                noResultsText: control.noResultsText
                // The menu's 300px includes its 4px top padding under the filter.
                maxHeight: control.filterable ? 296 : 300
            }
        }
    }
}
