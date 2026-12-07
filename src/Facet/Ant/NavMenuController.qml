// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Shared state of a NavMenu: the item palette for the light or dark menu
// theme (menu/style token.js and theme.js), the selection, and the chain of
// open submenu popups (vertical, horizontal and collapsed modes).
import QtQuick
import Facet.Ant

QtObject {
    id: root

    required property AntToken token
    property bool dark: false
    property var selectedKeys: []
    // Keys of the submenus whose popups are open, outermost first.
    property var openPath: []
    property Component popupComponent: null
    // Collapsed inline menus show their items as tooltips.
    property bool collapsed: false

    signal itemClicked(string key)

    // ---- Palette ------------------------------------------------------------
    readonly property color itemBg: dark ? "#001529" : token.colorBgContainer
    readonly property color subMenuItemBg: dark ? "#000c17" : token.colorFillAlter
    readonly property color popupBg: dark ? "#001529" : token.colorBgElevated
    readonly property color itemColor: dark ? Qt.rgba(1, 1, 1, 0.65) : token.colorText
    readonly property color itemHoverColor: dark ? "#ffffff" : token.colorText
    readonly property color itemHoverBg: dark ? "transparent" : token.colorBgTextHover
    readonly property color itemActiveBg: dark ? "transparent" : token.controlItemBgActive
    readonly property color itemSelectedColor: dark ? "#ffffff" : token.colorPrimary
    readonly property color itemSelectedBg: dark ? token.colorPrimary : token.controlItemBgActive
    readonly property color groupTitleColor: dark ? Qt.rgba(1, 1, 1, 0.65) : token.colorTextDescription
    readonly property color itemDisabledColor: dark ? Qt.rgba(1, 1, 1, 0.25) : token.colorTextDisabled
    readonly property color dangerItemColor: token.colorError
    readonly property color dangerItemHoverColor: dark ? token.colorErrorHover : token.colorError
    readonly property color dangerItemSelectedColor: dark ? "#ffffff" : token.colorError
    readonly property color dangerItemSelectedBg: dark ? token.colorError : token.colorErrorBg
    readonly property color dangerItemActiveBg: dark ? token.colorError : token.colorErrorBg
    readonly property color horizontalItemSelectedColor: dark ? "#ffffff" : token.colorPrimary
    readonly property color horizontalItemHoverColor: dark ? "#ffffff" : token.colorPrimary
    readonly property color horizontalItemSelectedBg: dark ? token.colorPrimary : "transparent"
    readonly property real activeBarHeight: dark ? 0 : token.lineWidthBold
    readonly property real activeBarBorderWidth: dark ? 0 : token.lineWidth

    // ---- Metrics ------------------------------------------------------------
    readonly property real itemHeight: token.controlHeightLG
    readonly property real itemMargin: token.marginXXS
    readonly property real itemPadding: token.padding
    readonly property real iconSize: token.fontSize
    readonly property real iconGap: token.controlHeightSM - token.fontSize
    readonly property real arrowSize: token.fontSize / 7 * 5
    // Submenu titles keep room for the arrow: arrow + padding + marginXS.
    readonly property real submenuPaddingEnd: arrowSize + token.padding + token.marginXS

    // ---- Items --------------------------------------------------------------
    function keyOf(item: var): string {
        return item && item.key !== undefined ? String(item.key) : ""
    }
    function kindOf(item: var): string {
        if (!item)
            return "none"
        if (item.type === "divider")
            return "divider"
        if (item.type === "group")
            return "group"
        return item.children && item.children.length > 0 ? "submenu" : "item"
    }
    function isSelected(key: string): bool {
        return key.length > 0 && selectedKeys.indexOf(key) >= 0
    }
    // True when a descendant of `item` is selected (antd's submenu-selected).
    function containsSelected(item: var): bool {
        const children = item && item.children ? item.children : []
        for (let i = 0; i < children.length; ++i) {
            if (isSelected(keyOf(children[i])) || containsSelected(children[i]))
                return true
        }
        return false
    }
    function select(key: string) {
        closePopups()
        itemClicked(key)
    }

    // ---- Popups -------------------------------------------------------------
    function isOpen(level: int, key: string): bool {
        return openPath.length > level && openPath[level] === key
    }
    // Hovering a row at `level` keeps the popups up to it open and, for a
    // submenu, opens its popup (antd's hover trigger).
    function hoverRow(level: int, key: string, submenu: bool) {
        closeTimer.stop()
        const path = openPath.slice(0, level)
        if (submenu)
            path.push(key)
        if (path.join("\u0001") !== openPath.join("\u0001"))
            openPath = path
    }
    function keepOpen() {
        closeTimer.stop()
    }
    // Leaving a row or popup closes everything after subMenuCloseDelay (0.1s)
    // unless another part of the chain is entered in time.
    function scheduleClose() {
        closeTimer.restart()
    }
    function closePopups() {
        closeTimer.stop()
        if (openPath.length > 0)
            openPath = []
    }

    readonly property Timer closeTimer: Timer {
        interval: 100
        onTriggered: root.closePopups()
    }
}
