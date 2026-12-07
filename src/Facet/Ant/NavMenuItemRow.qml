// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A NavMenu item or submenu title (menu/style): itemHeight rows with the
// icon 10px before the label, the hover / pressed / selected colors of the
// menu theme, and the submenu arrow. In popup-based menus a submenu opens
// its popup on hover; inline submenus emit toggled() on click.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

Item {
    id: row

    required property NavMenuController controller
    required property var item
    // Popup chain level of the list this row is in (0 for the menu itself).
    property int level: 0
    property real indent: 16
    property real radius: 8
    property bool collapsed: false
    // "inline" (v / ^), "popup" (>) or "none".
    property string arrowMode: "inline"
    property bool open: false
    property bool usePopup: false

    signal toggled()

    readonly property AntToken __t: controller.token
    readonly property string key: controller.keyOf(item)
    readonly property bool submenu: controller.kindOf(item) === "submenu"
    readonly property bool disabled: item.disabled === true
    readonly property bool danger: item.danger === true
    readonly property bool selected: !submenu && controller.isSelected(key)
    readonly property bool childSelected: submenu && controller.containsSelected(item)
    readonly property bool hovered: area.containsMouse && !disabled
    readonly property bool pressed: area.pressed && !disabled
    readonly property bool popupOpen: usePopup && submenu && controller.isOpen(level, key)

    readonly property color textColor: disabled ? controller.itemDisabledColor
        : selected ? (danger ? controller.dangerItemSelectedColor : controller.itemSelectedColor)
        : danger ? (hovered ? controller.dangerItemHoverColor : controller.dangerItemColor)
        : childSelected ? controller.itemSelectedColor
        : (hovered || popupOpen) ? controller.itemHoverColor : controller.itemColor
    readonly property color backgroundColor: disabled ? "transparent"
        : selected ? (danger ? controller.dangerItemSelectedBg : controller.itemSelectedBg)
        : pressed ? (danger ? controller.dangerItemActiveBg : controller.itemActiveBg)
        : (hovered || popupOpen) ? controller.itemHoverBg : "transparent"
    readonly property real endPadding: submenu && arrowMode !== "none" ? controller.submenuPaddingEnd : controller.itemPadding

    implicitWidth: collapsed ? controller.itemHeight : indent + content.implicitWidth + endPadding
    implicitHeight: controller.itemHeight

    // antd shows the label of a collapsed menu's items as a tooltip.
    T.ToolTip.visible: collapsed && !submenu && hovered
    T.ToolTip.text: item.label ?? ""

    Rectangle {
        anchors.fill: parent
        radius: row.radius
        color: row.backgroundColor
        Behavior on color {
            ColorAnimation { duration: row.__t.motionDurationSlow }
        }
    }

    NavRowContent {
        id: content
        visible: !row.collapsed
        x: row.indent
        width: Math.max(0, row.width - row.indent - row.endPadding)
        height: parent.height
        text: row.item.label ?? ""
        iconName: row.item.icon ?? ""
        font.pixelSize: row.__t.fontSize
        color: row.textColor
        iconSize: row.controller.iconSize
        spacing: row.controller.iconGap
        Behavior on color {
            ColorAnimation { duration: row.__t.motionDurationSlow }
        }
    }

    Icon {
        visible: row.collapsed
        anchors.centerIn: parent
        name: row.item.icon ?? ""
        size: row.__t.fontSizeLG
        color: row.textColor
    }

    NavMenuArrow {
        visible: row.submenu && row.arrowMode !== "none" && !row.collapsed
        x: row.width - row.__t.margin - width
        anchors.verticalCenter: parent.verticalCenter
        size: row.controller.arrowSize
        direction: row.arrowMode === "popup" ? "right" : row.open ? "up" : "down"
        color: row.textColor
        duration: row.__t.motionDurationSlow
        easing: row.__t.motionEaseInOut
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: row.disabled ? Qt.ArrowCursor : Qt.PointingHandCursor
        onContainsMouseChanged: {
            if (row.disabled)
                return
            if (containsMouse)
                row.controller.hoverRow(row.level, row.key, row.submenu && row.usePopup)
            else if (row.usePopup || row.level > 0)
                row.controller.scheduleClose()
        }
        onClicked: {
            if (row.disabled)
                return
            if (!row.submenu)
                row.controller.select(row.key)
            else if (row.usePopup)
                row.controller.hoverRow(row.level, row.key, true)
            else
                row.toggled()
        }
    }

    NavMenuPopupHost {
        x: row.width
        y: -row.controller.itemMargin
        controller: row.controller
        item: row.submenu && row.usePopup ? row.item : null
        level: row.level + 1
        open: row.popupOpen
    }
}
