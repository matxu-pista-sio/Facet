// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Menu (menu/style): navigation menus for sidebars and headers. (Qt's
// own Menu is the popup menu, antd's Dropdown.)
//
//     NavMenu {
//         width: 256
//         selectedKeys: ["1"]
//         openKeys: ["sub1"]
//         items: [
//             { key: "sub1", label: "Navigation One", icon: "MailOutlined", children: [
//                 { key: "g1", label: "Item 1", type: "group", children: [
//                     { key: "1", label: "Option 1" },
//                     { key: "2", label: "Option 2" } ] } ] },
//             { key: "sub2", label: "Navigation Two", icon: "AppstoreOutlined", children: [
//                 { key: "5", label: "Option 5" },
//                 { key: "sub3", label: "Submenu", children: [ { key: "7", label: "Option 7" } ] } ] },
//             { type: "divider" },
//             { key: "9", label: "Danger", icon: "DeleteOutlined", danger: true },
//             { key: "10", label: "Disabled", disabled: true }
//         ]
//         onSelect: key => console.log("selected", key)
//     }
//
//     NavMenu { mode: NavMenu.Horizontal; ... }     // header menu with an underline
//     NavMenu { mode: NavMenu.Vertical; ... }       // submenus open as popups
//     NavMenu { inlineCollapsed: true; ... }        // 80px icon-only sidebar
//     NavMenu { menuTheme: "dark"; ... }            // the #001529 dark menu
//
// Items are { key, label, icon (an Ant icon name), children, disabled, danger,
// type: "group" | "divider" }. Inline submenus expand in place (openKeys,
// openChange); in vertical, horizontal and collapsed menus they open popups
// on hover. Clicking an item selects it: selectedKeys becomes [key] and
// select(key) is emitted. menuTheme is independent of Ant.theme, as in antd.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

Item {
    id: root

    enum Mode { Inline, Vertical, Horizontal }

    property int mode: NavMenu.Inline
    property string menuTheme: "light"
    property var items: []
    property var selectedKeys: []
    property var openKeys: []
    property bool inlineCollapsed: false
    property int inlineIndent: 24

    signal select(string key)
    signal openChange(var openKeys)

    readonly property AntToken __t: Ant.token
    readonly property bool __horizontal: mode === NavMenu.Horizontal
    readonly property bool __collapsed: mode === NavMenu.Inline && inlineCollapsed
    readonly property bool __inline: mode === NavMenu.Inline && !inlineCollapsed
    readonly property real __horizontalHeight: Math.round(__t.controlHeightLG * 1.15)

    readonly property NavMenuController __controller: NavMenuController {
        token: root.__t
        dark: root.menuTheme === "dark"
        selectedKeys: root.selectedKeys
        popupComponent: popupComponent
        collapsed: root.__collapsed
        onItemClicked: key => {
            root.selectedKeys = [key]
            root.select(key)
        }
    }

    // Rows of the vertical / inline list. Groups expand in place; submenus
    // expand in place only in inline mode.
    readonly property var __rows: {
        const rows = []
        const controller = __controller
        const inline = __inline
        function walk(list, level, parents, inSub) {
            for (let i = 0; i < list.length; ++i) {
                const it = list[i]
                const kind = controller.kindOf(it)
                if (kind === "none")
                    continue
                rows.push({ item: it, kind: kind, level: level, parents: parents,
                            subStart: inSub && i === 0, groupChild: false })
                if (kind === "group") {
                    const start = rows.length
                    walk(it.children ?? [], level + 1, parents, false)
                    for (let j = start; j < rows.length; ++j)
                        rows[j].groupChild = rows[j].groupChild || rows[j].level === level + 1
                } else if (kind === "submenu" && inline) {
                    walk(it.children, level + 1, parents.concat([controller.keyOf(it)]), true)
                }
            }
        }
        walk(items, 1, [], false)
        return rows
    }

    function toggleOpen(key: string) {
        const keys = openKeys.slice()
        const i = keys.indexOf(key)
        if (i >= 0)
            keys.splice(i, 1)
        else
            keys.push(key)
        openKeys = keys
        openChange(keys)
    }

    implicitWidth: __horizontal ? horizontalRow.implicitWidth
                 : __collapsed ? __t.controlHeightLG * 2 : 256
    implicitHeight: __horizontal ? __horizontalHeight + __controller.activeBarBorderWidth
                  : verticalList.implicitHeight + 2 * __controller.itemMargin

    // The width animates when the inline menu collapses, as in antd.
    Behavior on implicitWidth {
        enabled: root.mode === NavMenu.Inline
        NumberAnimation { duration: root.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: [0.2, 0, 0, 1, 1, 1] }
    }

    Component {
        id: popupComponent
        NavMenuPopup {
            controller: root.__controller
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.__controller.itemBg
    }

    // Light inline / vertical menus end with a 1px colorSplit line;
    // horizontal ones sit on it.
    Rectangle {
        visible: !root.__horizontal && root.__controller.activeBarBorderWidth > 0
        anchors.right: parent.right
        width: root.__controller.activeBarBorderWidth
        height: parent.height
        color: root.__t.colorSplit
    }
    Rectangle {
        visible: root.__horizontal && root.__controller.activeBarBorderWidth > 0
        anchors.bottom: parent.bottom
        width: parent.width
        height: root.__controller.activeBarBorderWidth
        color: root.__t.colorSplit
    }

    // ---- Inline, vertical and collapsed ---------------------------------------
    Column {
        id: verticalList
        visible: !root.__horizontal
        y: root.__controller.itemMargin
        width: parent.width - root.__controller.activeBarBorderWidth

        Repeater {
            model: root.__horizontal ? [] : root.__rows

            delegate: Item {
                id: rowItem

                required property var modelData
                required property int index

                readonly property string kind: modelData.kind
                readonly property real gapAbove: index === 0 ? 0 : root.__controller.itemMargin
                readonly property bool shown: {
                    const parents = modelData.parents
                    for (let i = 0; i < parents.length; ++i) {
                        if (root.openKeys.indexOf(parents[i]) < 0)
                            return false
                    }
                    return true
                }
                readonly property real fullHeight: gapAbove
                    + (kind === "divider" ? root.__t.lineWidth
                       : kind === "group" ? root.__t.fontHeight + 2 * root.__t.paddingXS
                       : root.__controller.itemHeight)

                width: verticalList.width
                height: shown ? fullHeight : 0
                opacity: shown ? 1 : 0
                visible: height > 0
                clip: height < fullHeight

                Behavior on height {
                    NumberAnimation { duration: root.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.__t.motionEaseInOut }
                }
                Behavior on opacity {
                    NumberAnimation { duration: root.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.__t.motionEaseInOut }
                }

                // Inline submenu background (subMenuItemBg); the margin above
                // a submenu's first row is outside it.
                Rectangle {
                    visible: root.__inline && rowItem.modelData.parents.length > 0
                    anchors.fill: parent
                    anchors.topMargin: rowItem.modelData.subStart && rowItem.modelData.parents.length === 1 ? rowItem.gapAbove : 0
                    color: root.__controller.subMenuItemBg
                }

                Rectangle {
                    visible: rowItem.kind === "divider"
                    y: rowItem.gapAbove
                    width: parent.width
                    height: root.__t.lineWidth
                    color: root.__t.colorSplit
                }

                Text {
                    visible: rowItem.kind === "group"
                    y: rowItem.gapAbove
                    x: root.__collapsed ? root.__t.paddingXS
                     : rowItem.modelData.parents.length > 0 ? root.__t.paddingXL : root.__t.padding
                    width: parent.width - x - (root.__collapsed ? root.__t.paddingXS : root.__t.padding)
                    height: parent.height - rowItem.gapAbove
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: rowItem.modelData.item.label ?? ""
                    font.pixelSize: root.__t.fontSize
                    color: root.__controller.groupTitleColor
                }

                NavMenuItemRow {
                    visible: rowItem.kind === "item" || rowItem.kind === "submenu"
                    x: root.__controller.itemMargin
                    y: rowItem.gapAbove
                    width: parent.width - 2 * root.__controller.itemMargin
                    height: root.__controller.itemHeight
                    controller: root.__controller
                    item: rowItem.modelData.item
                    level: 0
                    indent: root.__inline ? rowItem.modelData.level * root.inlineIndent
                          : rowItem.modelData.groupChild ? root.__t.fontSize * 2 : root.__controller.itemPadding
                    radius: root.__t.borderRadiusLG
                    collapsed: root.__collapsed
                    arrowMode: root.__inline ? "inline" : "popup"
                    open: root.__inline && root.openKeys.indexOf(root.__controller.keyOf(rowItem.modelData.item)) >= 0
                    usePopup: !root.__inline
                    onToggled: root.toggleOpen(root.__controller.keyOf(rowItem.modelData.item))
                }
            }
        }
    }

    // ---- Horizontal ----------------------------------------------------------
    Row {
        id: horizontalRow
        visible: root.__horizontal
        // top: activeBarBorderWidth, so the underline covers the bottom line.
        y: root.__controller.activeBarBorderWidth

        Repeater {
            model: root.__horizontal ? root.items : []

            delegate: Item {
                id: entry

                required property var modelData

                readonly property NavMenuController controller: root.__controller
                readonly property string key: controller.keyOf(modelData)
                readonly property bool submenu: controller.kindOf(modelData) === "submenu"
                readonly property bool disabled: modelData.disabled === true
                readonly property bool danger: modelData.danger === true
                readonly property bool selected: !submenu && controller.isSelected(key)
                readonly property bool childSelected: submenu && controller.containsSelected(modelData)
                readonly property bool popupOpen: submenu && controller.isOpen(0, key)
                readonly property bool hovered: area.containsMouse && !disabled
                readonly property bool active: selected || childSelected || hovered || popupOpen
                readonly property color textColor: disabled ? controller.itemDisabledColor
                    : danger ? (selected ? controller.dangerItemSelectedColor : controller.dangerItemColor)
                    : (selected || childSelected) ? controller.horizontalItemSelectedColor
                    : (hovered || popupOpen) ? controller.horizontalItemHoverColor : controller.itemColor

                visible: controller.kindOf(modelData) === "item" || submenu
                implicitWidth: content.implicitWidth + 2 * controller.itemPadding
                implicitHeight: root.__horizontalHeight
                width: implicitWidth
                height: implicitHeight

                Rectangle {
                    anchors.fill: parent
                    color: (entry.selected || entry.childSelected) ? entry.controller.horizontalItemSelectedBg : "transparent"
                }

                NavRowContent {
                    id: content
                    x: entry.controller.itemPadding
                    width: parent.width - 2 * entry.controller.itemPadding
                    height: parent.height
                    text: entry.modelData.label ?? ""
                    iconName: entry.modelData.icon ?? ""
                    font.pixelSize: root.__t.fontSize
                    color: entry.textColor
                    iconSize: entry.controller.iconSize
                    spacing: entry.controller.iconGap
                    Behavior on color {
                        ColorAnimation { duration: root.__t.motionDurationSlow }
                    }
                }

                // The 2px underline, inset by itemPaddingInline.
                Rectangle {
                    x: entry.controller.itemPadding
                    width: parent.width - 2 * entry.controller.itemPadding
                    height: entry.controller.activeBarHeight
                    anchors.bottom: parent.bottom
                    color: entry.active && !entry.disabled
                           ? (entry.danger ? entry.controller.dangerItemColor : entry.controller.horizontalItemSelectedColor)
                           : "transparent"
                    Behavior on color {
                        ColorAnimation { duration: root.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: root.__t.motionEaseInOut }
                    }
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: entry.disabled ? Qt.ArrowCursor : Qt.PointingHandCursor
                    onContainsMouseChanged: {
                        if (entry.disabled)
                            return
                        if (containsMouse)
                            entry.controller.hoverRow(0, entry.key, entry.submenu)
                        else
                            entry.controller.scheduleClose()
                    }
                    onClicked: {
                        if (entry.disabled)
                            return
                        if (entry.submenu)
                            entry.controller.hoverRow(0, entry.key, true)
                        else
                            entry.controller.select(entry.key)
                    }
                }

                NavMenuPopupHost {
                    y: entry.height
                    controller: entry.controller
                    item: entry.submenu ? entry.modelData : null
                    level: 1
                    below: true
                    open: entry.popupOpen
                }
            }
        }
    }
}
