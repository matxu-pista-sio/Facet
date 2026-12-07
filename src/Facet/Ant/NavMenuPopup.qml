// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The popup of a NavMenu submenu (menu/style, submenu-popup): popupBg,
// borderRadiusLG, boxShadowSecondary, min-width dropdownWidth (160), items
// with borderRadiusSM corners. It sits paddingXS (8px) away from its title
// (right of it, or below it in horizontal menus) and zooms in.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Popup {
    id: popup

    required property NavMenuController controller
    property var items: []
    // Key of the submenu this popup belongs to.
    property string key
    property int level: 1
    property bool below: false

    readonly property AntToken __t: controller.token
    // One level of rows: groups are expanded, submenus open further popups.
    readonly property var __rows: {
        const rows = []
        for (let i = 0; i < items.length; ++i) {
            const it = items[i]
            const kind = controller.kindOf(it)
            if (kind === "none")
                continue
            if (kind === "group") {
                rows.push({ kind: "group", item: it, groupChild: false })
                const children = it.children ?? []
                for (let j = 0; j < children.length; ++j)
                    rows.push({ kind: controller.kindOf(children[j]), item: children[j], groupChild: true })
            } else {
                rows.push({ kind: kind, item: it, groupChild: false })
            }
        }
        return rows
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 0
    leftPadding: below ? 0 : __t.paddingXS
    topPadding: below ? __t.paddingXS : 0
    margins: 0
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent
    // Closed by Escape or a press outside (not by the menu): close the chain.
    onClosed: if (controller.isOpen(level - 1, key)) controller.closePopups()

    // antd zoom-big (vertical) / slide-up (horizontal): scale 0.8 -> 1 and fade.
    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: popup.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: popup.__t.motionEaseOutCirc }
        NumberAnimation { property: "scale"; from: 0.8; to: 1; duration: popup.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: popup.__t.motionEaseOutCirc }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; to: 0; duration: popup.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: popup.__t.motionEaseInOut }
    }

    // The gap towards the title stays transparent.
    background: Item { }

    contentItem: Item {
        implicitWidth: Math.max(popup.__t.controlHeightLG * 4, list.implicitWidth + 2 * popup.controller.itemMargin)
        implicitHeight: list.implicitHeight + 2 * popup.controller.itemMargin
        transformOrigin: Item.TopLeft

        HoverHandler {
            onHoveredChanged: hovered ? popup.controller.keepOpen() : popup.controller.scheduleClose()
        }

        BoxShadow {
            anchors.fill: parent
            layers: popup.__t.boxShadowSecondary
            radius: popup.__t.borderRadiusLG
        }
        Rectangle {
            anchors.fill: parent
            radius: popup.__t.borderRadiusLG
            color: popup.controller.popupBg
        }

        Column {
            id: list
            x: popup.controller.itemMargin
            y: popup.controller.itemMargin
            width: parent.width - 2 * popup.controller.itemMargin
            spacing: popup.controller.itemMargin

            Repeater {
                model: popup.__rows
                delegate: Item {
                    id: rowItem
                    required property var modelData
                    width: list.width
                    implicitWidth: modelData.kind === "group" ? groupTitle.implicitWidth
                                 : modelData.kind === "divider" ? 0 : menuRow.implicitWidth
                    height: modelData.kind === "divider" ? popup.__t.lineWidth
                          : modelData.kind === "group" ? popup.__t.fontHeight + 2 * popup.__t.paddingXS
                          : popup.controller.itemHeight

                    Rectangle {
                        visible: rowItem.modelData.kind === "divider"
                        x: -popup.controller.itemMargin
                        width: parent.width + 2 * popup.controller.itemMargin
                        height: popup.__t.lineWidth
                        color: popup.__t.colorSplit
                    }
                    Text {
                        id: groupTitle
                        visible: rowItem.modelData.kind === "group"
                        x: popup.__t.padding - popup.controller.itemMargin
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 0
                        rightPadding: popup.__t.padding
                        text: rowItem.modelData.item.label ?? ""
                        font.pixelSize: popup.__t.fontSize
                        color: popup.controller.groupTitleColor
                    }
                    NavMenuItemRow {
                        id: menuRow
                        visible: rowItem.modelData.kind === "item" || rowItem.modelData.kind === "submenu"
                        width: parent.width
                        height: parent.height
                        controller: popup.controller
                        item: rowItem.modelData.item
                        level: popup.level
                        indent: rowItem.modelData.groupChild ? popup.__t.fontSize * 2 : popup.controller.itemPadding
                        radius: popup.__t.borderRadiusSM
                        arrowMode: "popup"
                        usePopup: true
                    }
                }
            }
        }
    }
}
