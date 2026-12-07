// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One cell of a Descriptions grid (descriptions/style/index.js).
//   part "item":    label + ":" + content side by side (horizontal layout)
//   part "label":   the label only (vertical layout, top row)
//   part "content": the content only (vertical layout, bottom row)
// Plain cells have 16px (itemPaddingEnd) on the right and the row gap at
// the bottom; bordered cells are padded boxes with colorSplit lines and a
// colorFillAlter label background.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    required property var entry
    property string part: "item"
    property bool bordered
    property bool colon: true
    property real labelWidth: 0     // bordered horizontal: the label cell width
    property real padV: 16
    property real padH: 24
    property real gapV: 16
    property real gapH: 16
    property bool firstRow
    property bool lastRow
    property bool firstInRow
    property bool lastInRow

    readonly property bool __showLabel: part !== "content"
    readonly property bool __showContent: part !== "label"
    readonly property real __innerRadius: Math.max(0, token.borderRadiusLG - token.lineWidth)
    readonly property bool __hasItems: !!entry && !!entry.content && entry.content.length > 0
    readonly property string __colonText: colon && part === "item" && !bordered ? ":" : ""

    // ---------------------------------------------------------------- plain
    readonly property real __plainRight: lastInRow ? 0 : gapH
    readonly property real __plainBottom: lastRow ? 0 : gapV

    // ---------------------------------------------------------------- sizes
    readonly property real __labelCellWidth: bordered && part === "item" ? labelWidth : 0
    readonly property real __contentHeight: __hasItems ? itemHolder.childrenRect.height : contentText.implicitHeight

    implicitHeight: {
        if (bordered) {
            const label = __showLabel ? labelText.implicitHeight : 0
            const content = __showContent ? __contentHeight : 0
            return Math.max(label, content) + 2 * padV + (lastRow ? 0 : token.lineWidth)
        }
        const label = __showLabel ? labelText.implicitHeight : 0
        const content = __showContent ? __contentHeight : 0
        return Math.max(label, content) + __plainBottom
    }

    // Bordered: label background (labelBg) with the outer corners rounded.
    Rectangle {
        visible: root.bordered && root.__showLabel
        x: 0
        y: 0
        width: root.part === "item" ? root.__labelCellWidth : parent.width
        height: parent.height - (root.lastRow ? 0 : root.token.lineWidth)
        topLeftRadius: root.firstRow && root.firstInRow ? root.__innerRadius : 0
        topRightRadius: root.part === "label" && root.firstRow && root.lastInRow ? root.__innerRadius : 0
        bottomLeftRadius: root.lastRow && root.firstInRow && root.part === "item" ? root.__innerRadius : 0
        color: root.token.colorFillAlter
    }
    // Bordered: line between label and content, and after the cell.
    Rectangle {
        visible: root.bordered && root.part === "item"
        x: root.__labelCellWidth - root.token.lineWidth
        width: root.token.lineWidth
        height: parent.height
        color: root.token.colorSplit
    }
    Rectangle {
        visible: root.bordered && !root.lastInRow
        anchors.right: parent.right
        width: root.token.lineWidth
        height: parent.height
        color: root.token.colorSplit
    }
    Rectangle {
        visible: root.bordered && !root.lastRow
        anchors.bottom: parent.bottom
        width: parent.width
        height: root.token.lineWidth
        color: root.token.colorSplit
    }

    // Label (labelColor; colorTextSecondary when bordered) and its colon.
    Text {
        id: labelText
        visible: root.__showLabel
        x: root.bordered ? root.padH : 0
        y: root.bordered ? root.padV : 0
        width: root.bordered
               ? Math.max(0, (root.part === "item" ? root.__labelCellWidth : root.width) - 2 * root.padH)
               : Math.min(implicitWidth, Math.max(0, root.width - root.__plainRight))
        text: root.entry ? root.entry.label : ""
        font.pixelSize: root.token.fontSize
        lineHeightMode: Text.FixedHeight
        lineHeight: root.token.fontHeight
        color: root.bordered ? root.token.colorTextSecondary : root.token.colorTextTertiary
        wrapMode: root.bordered ? Text.Wrap : Text.NoWrap
        elide: root.bordered ? Text.ElideNone : Text.ElideRight
    }
    Text {
        id: colonText
        visible: root.__colonText.length > 0
        // marginInline: colonMarginLeft (2) colonMarginRight (8); top -0.5px.
        x: labelText.x + labelText.width + root.token.marginXXS / 2
        y: labelText.y - 0.5
        text: root.__colonText
        font: labelText.font
        lineHeightMode: Text.FixedHeight
        lineHeight: root.token.fontHeight
        color: labelText.color
    }

    // Content: wrapping text, or the DescriptionsItem's own Items.
    readonly property real __contentX: {
        if (part === "content")
            return bordered ? padH : 0
        if (bordered)
            return __labelCellWidth + padH
        return labelText.width + token.marginXXS / 2 + (colonText.visible ? colonText.implicitWidth : 0) + token.marginXS
    }
    readonly property real __contentWidth: {
        if (part === "content")
            return Math.max(0, width - (bordered ? 2 * padH : __plainRight))
        if (bordered)
            return Math.max(0, width - __labelCellWidth - 2 * padH)
        return Math.max(0, width - __contentX - __plainRight)
    }

    Text {
        id: contentText
        visible: root.__showContent && !root.__hasItems
        x: root.__contentX
        y: root.bordered ? root.padV : 0
        width: root.__contentWidth
        text: root.entry ? root.entry.text : ""
        font.pixelSize: root.token.fontSize
        lineHeightMode: Text.FixedHeight
        lineHeight: root.token.fontHeight
        color: root.token.colorText
        wrapMode: Text.Wrap
    }
    Item {
        id: itemHolder
        visible: root.__showContent && root.__hasItems
        x: root.__contentX
        y: root.bordered ? root.padV : 0
        width: root.__contentWidth
        height: childrenRect.height
    }

    function __adoptItems() {
        if (!root.__hasItems || !root.__showContent)
            return
        let x = 0
        for (const item of root.entry.content) {
            item.parent = itemHolder
            item.x = x
            x += item.width + root.token.marginXS
        }
    }
    Component.onCompleted: __adoptItems()
    onEntryChanged: __adoptItems()
}
