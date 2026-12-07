// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// A row of a List: content on the left (text, a ListItemMeta or any
// Items), actions and an extra item on the right, and a split line below.
//
//     ListItem { text: "Racing car sprays burning fuel into crowd." }
//     ListItem {
//         actions: [ Label { text: "edit"; color: Ant.token.colorLink }, Label { text: "more" } ]
//         extra: Image { source: "cover.png" }
//         ListItemMeta { title: "Ant Design"; description: "A design language" }
//     }
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: item

    // Plain text content, used when the item has no children.
    property string text
    // Items shown on the right, separated by short split lines.
    property list<Item> actions
    // An item at the far right (e.g. a picture).
    property Item extra: null
    default property alias content: contentHolder.data

    readonly property bool __isAntListItem: true
    // The owning List (the item's parent is a Column inside the List).
    // Untyped on purpose: the markers are duck-typed.
    readonly property var __column: parent
    readonly property var __list: {
        const outer = __column ? __column.parent : null
        const list = outer ? outer.parent : null
        return list && list.__isAntList ? list : null
    }
    readonly property AntToken __t: Ant.token
    readonly property real __padV: __list ? __list.__padV : __t.paddingContentVertical
    readonly property real __padH: __list ? __list.__padH : 0
    readonly property bool __last: {
        const siblings = __column ? __column.children : []
        let last = null
        for (let i = siblings.length - 1; i >= 0; --i) {
            if (siblings[i].visible && siblings[i].__isAntListItem === true) {
                last = siblings[i]
                break
            }
        }
        return last === item
    }
    // The split line: under every item but the last, unless a footer follows.
    readonly property bool __splitLine: (!__list || __list.split) && (!__last || (!!__list && __list.__hasFooter))
    readonly property bool __hasChildren: contentHolder.children.length > 0

    readonly property real __actionsWidth: actionsRow.visible ? actionsRow.implicitWidth + __t.marginXXL : 0
    readonly property real __extraWidth: extra ? extra.implicitWidth + __t.marginLG : 0
    readonly property real __contentWidth: Math.max(0, width - 2 * __padH - __actionsWidth - __extraWidth)
    readonly property real __bodyHeight: Math.max(__hasChildren ? contentHolder.childrenRect.height : textItem.implicitHeight,
                                                  actionsRow.visible ? actionsRow.implicitHeight : 0,
                                                  extra ? extra.implicitHeight : 0)

    width: parent ? parent.width : implicitWidth
    implicitWidth: 320
    implicitHeight: 2 * __padV + __bodyHeight + (__splitLine ? __t.lineWidth : 0)

    Text {
        id: textItem
        visible: !item.__hasChildren
        x: item.__padH
        y: item.__padV + (item.__bodyHeight - implicitHeight) / 2
        width: item.__contentWidth
        text: item.text
        font.pixelSize: item.__t.fontSize
        lineHeightMode: Text.FixedHeight
        lineHeight: item.__t.fontHeight
        color: item.__t.colorText
        wrapMode: Text.Wrap
    }

    Item {
        id: contentHolder
        x: item.__padH
        y: item.__padV + (item.__bodyHeight - childrenRect.height) / 2
        width: item.__contentWidth
        height: childrenRect.height
    }

    // Actions: padding 0 8 (none before the first), colorTextDescription,
    // with a short colorSplit line between them.
    Row {
        id: actionsRow
        visible: item.actions.length > 0
        x: item.width - item.__padH - item.__extraWidth - implicitWidth
        y: item.__padV + (item.__bodyHeight - implicitHeight) / 2
        Repeater {
            model: item.actions
            delegate: Item {
                id: actionCell
                required property Item modelData
                required property int index
                readonly property bool __lastAction: index === item.actions.length - 1
                implicitWidth: (index === 0 ? 0 : item.__t.paddingXS) + modelData.implicitWidth
                               + (__lastAction ? 0 : item.__t.paddingXS)
                implicitHeight: Math.max(item.__t.fontHeight, modelData.implicitHeight)
                Component.onCompleted: {
                    modelData.parent = actionCell
                    modelData.x = index === 0 ? 0 : item.__t.paddingXS
                    modelData.anchors.verticalCenter = actionCell.verticalCenter
                }
                Rectangle {
                    visible: !actionCell.__lastAction
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: item.__t.lineWidth
                    height: item.__t.fontHeight - 2 * item.__t.marginXXS
                    color: item.__t.colorSplit
                }
            }
        }
    }

    Item {
        id: extraHolder
        x: item.width - item.__padH - width
        y: item.__padV + (item.__bodyHeight - height) / 2
        width: item.extra ? item.extra.implicitWidth : 0
        height: item.extra ? item.extra.implicitHeight : 0
        Component.onCompleted: item.__placeExtra()
    }

    function __placeExtra() {
        if (item.extra)
            item.extra.parent = extraHolder
    }
    onExtraChanged: __placeExtra()

    Rectangle {
        visible: item.__splitLine
        anchors.bottom: parent.bottom
        width: parent.width
        height: item.__t.lineWidth
        color: item.__t.colorSplit
    }
}
