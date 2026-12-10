// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Omnibar (@blueprintjs/select, spec section 39): a command
// palette. A 500px search panel near the top of the window, over a light
// backdrop, with the matching items listed under the field.
//
//     Omnibar {
//         id: omnibar
//         items: commands; textRole: "name"; labelRole: "shortcut"
//         onItemSelected: (item, index) => item.run()
//     }
//     Shortcut { sequence: "Ctrl+K"; onActivated: omnibar.open() }
//
// Typing filters the items; Up / Down move the active row, Enter picks it
// (and closes, unless closeOnSelect is false), Escape or a click on the
// backdrop closes. Items, filtering, `delegate` and createNewItemFromQuery
// work as in Select.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Facet.Blueprint

T.Popup {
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

    property alias activeItem: queries.activeItem
    property alias query: queries.query
    readonly property alias filteredItems: queries.filteredItems
    readonly property alias activeIndex: queries.activeIndex
    property alias resetOnQuery: queries.resetOnQuery
    property bool resetOnSelect
    property bool closeOnSelect: true
    property string placeholderText: qsTr("Search...")
    readonly property bool isOpen: visible

    signal itemSelected(var item, int index)

    // Picks the item on a row of the list, as a click does.
    function selectRow(row: int): bool {
        return queries.selectRow(row)
    }

    // Centered at 20% of the window height, wherever the Omnibar is declared.
    function __place() {
        const win = parent ? parent.Window.window : null
        if (!win)
            return
        const origin = parent.mapFromItem(null, 0, 0)
        x = Math.round(origin.x + (win.width - width) / 2)
        y = Math.round(origin.y + win.height * 0.2)
    }
    function __select(item: var, index: int) {
        if (closeOnSelect)
            close()
        if (resetOnSelect)
            queries.resetQuery()
        itemSelected(item, index)
    }

    Blueprint.theme: parent ? parent.Blueprint.theme : Blueprint.System

    width: 500
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    padding: 0
    modal: true
    dim: true
    focus: true
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside
    font.pixelSize: Tokens.fontSize

    onAboutToShow: __place()
    onOpened: input.forceActiveFocus()
    Connections {
        target: control.parent ? control.parent.Window.window : null
        function onWidthChanged() { control.__place() }
        function onHeightChanged() { control.__place() }
    }

    // Blueprint fades (and un-blurs) the omnibar over 200 ms.
    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Tokens.layoutTransitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Tokens.layoutTransitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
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

    contentItem: ColumnLayout {
        spacing: 0

        // A large InputGroup without its box and focus ring.
        InputGroup {
            id: input
            Layout.fillWidth: true
            focus: true
            leftIcon: "search"
            placeholderText: control.placeholderText
            Blueprint.size: Blueprint.Large
            text: queries.query
            onTextEdited: queries.query = text
            background: Item {
                implicitWidth: 500
                implicitHeight: 40
            }
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Down || event.key === Qt.Key_Up) {
                    queries.moveActive(event.key === Qt.Key_Down ? 1 : -1)
                    event.accepted = true
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    queries.selectActive()
                    event.accepted = true
                }
            }
        }
        // The menu's top edge: inset 0 1px 0 #111418/15% (in both themes).
        Rectangle {
            visible: menu.visible
            Layout.fillWidth: true
            implicitHeight: 1
            color: Tokens.alpha(Colors.black, 0.15)
        }
        SelectMenu {
            id: menu
            visible: rowCount > 0
            Layout.fillWidth: true
            Layout.preferredHeight: implicitHeight
            queryList: queries
            itemDelegate: control.delegate
            noResultsText: control.noResultsText
            // 4px padding, the first pixel of which is the line above.
            topMargin: 3
            bottomMargin: 4
            leftMargin: 4
            rightMargin: 4
            maxHeight: control.parent && control.parent.Window.window
                       ? control.parent.Window.window.height * 0.6 - 40 : 400
        }
    }

    background: SurfaceBackground {
        color: Tokens.of(control.Blueprint.dark).popover
        dark: control.Blueprint.dark
        elevation: 4
        radius: Tokens.radius
    }

    T.Overlay.modal: Rectangle {
        color: Tokens.alpha(Colors.black, 0.2)
        Behavior on opacity {
            NumberAnimation { duration: Tokens.layoutTransitionDuration }
        }
    }
    T.Overlay.modeless: Rectangle { color: "transparent" }
}
