// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Descriptions: label / content pairs in a grid of `column` columns.
//
//     Descriptions {
//         title: "User Info"
//         extra: Button { text: "Edit"; Ant.type: Ant.Primary }
//         DescriptionsItem { label: "UserName"; text: "Zhou Maomao" }
//         DescriptionsItem { label: "Telephone"; text: "1810000000" }
//         DescriptionsItem { label: "Address"; span: 2; text: "No. 18, Wantang Road" }
//     }
//     Descriptions {
//         bordered: true
//         column: 2
//         size: "small"                         // "default", "middle" or "small"
//         layout: "vertical"                    // or "horizontal" (default)
//         items: [ { label: "Product", text: "Cloud Database" }, { label: "Billing", text: "Prepaid", span: 1 } ]
//     }
//
// The last item of each row fills the rest of the row, like antd. Plain
// rows use equal column widths; bordered rows size the label cells to
// their text. Ant.size Small sets size "small" by default.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    property string title
    // Right side of the header, e.g. a Button.
    property Item extra: null
    property bool bordered: false
    property int column: 3
    // "horizontal": label and content side by side; "vertical": label above content.
    property string layout: "horizontal"
    property bool colon: true
    property string size: Ant.size === Ant.Small ? "small" : "default"
    // Items as data: [{ label, text (or children / content), span }]. Used
    // when there are no DescriptionsItem children.
    property var items: []
    default property list<DescriptionsItem> descriptionItems

    readonly property AntToken __t: Ant.token
    readonly property bool __vertical: layout === "vertical"
    readonly property int __columns: Math.max(1, column)
    // Bordered cell padding: 16 24, middle 12 24, small 8 16.
    readonly property real __padV: size === "middle" ? __t.paddingSM : size === "small" ? __t.paddingXS : __t.padding
    readonly property real __padH: size === "small" ? __t.padding : __t.paddingLG
    // Plain item spacing: itemPaddingBottom 16 (middle 12, small 8), itemPaddingEnd 16.
    readonly property real __gapV: size === "middle" ? __t.paddingSM : size === "small" ? __t.paddingXS : __t.padding
    readonly property real __gapH: __t.padding

    readonly property var __entries: {
        const list = []
        if (root.descriptionItems.length > 0) {
            for (const d of root.descriptionItems)
                list.push({ label: d.label, text: d.text, span: d.span, content: d.content })
        } else {
            for (const it of (root.items || []))
                list.push({ label: it.label ?? "", text: String(it.text ?? it.children ?? it.content ?? ""),
                            span: it.span ?? 1, content: [] })
        }
        return list
    }
    // Rows of { entry, start, span }; the last cell of a row fills it.
    readonly property var __rows: {
        const rows = []
        let current = []
        let used = 0
        for (const e of root.__entries) {
            const span = Math.max(1, Math.min(root.__columns, e.span || 1))
            if (used + span > root.__columns && current.length > 0) {
                rows.push(current)
                current = []
                used = 0
            }
            current.push({ entry: e, start: used, span: span })
            used += span
            if (used === root.__columns) {
                rows.push(current)
                current = []
                used = 0
            }
        }
        if (current.length > 0)
            rows.push(current)
        for (const r of rows) {
            const last = r[r.length - 1]
            last.span = root.__columns - last.start
        }
        return rows
    }
    // Bordered horizontal: the width of each grid column's label cell.
    readonly property var __labelWidths: {
        const widths = new Array(root.__columns).fill(0)
        if (!root.bordered || root.__vertical)
            return widths
        for (const r of root.__rows) {
            for (const c of r)
                widths[c.start] = Math.max(widths[c.start], Math.ceil(metrics.advanceWidth(c.entry.label)) + 2 * root.__padH)
        }
        return widths
    }

    function __cellGeometry(cell: var): var {
        const W = root.width - (root.bordered ? 2 * root.__t.lineWidth : 0)
        if (root.__vertical || !root.bordered) {
            const unit = W / root.__columns
            return { x: cell.start * unit, width: cell.span * unit, labelWidth: 0 }
        }
        const labels = root.__labelWidths
        let labelSum = 0
        for (const w of labels)
            labelSum += w
        const unit = Math.max(0, (W - labelSum) / root.__columns)
        let x = 0
        for (let c = 0; c < cell.start; ++c)
            x += labels[c] + unit
        let width = cell.span * unit
        for (let c = cell.start + 1; c < cell.start + cell.span; ++c)
            width += labels[c]
        return { x: x, width: labels[cell.start] + width, labelWidth: labels[cell.start] }
    }

    implicitWidth: 480
    implicitHeight: header.height + (header.visible ? root.__t.fontSizeSM * root.__t.lineHeightSM : 0) + grid.height

    FontMetrics {
        id: metrics
        font.pixelSize: root.__t.fontSize
    }

    // ---- Header: title (fontSizeLG, weight 600) and extra; 20px below.
    Item {
        id: header
        visible: root.title.length > 0 || root.extra !== null
        width: parent.width
        height: visible ? Math.max(titleText.implicitHeight, extraHolder.height) : 0

        Text {
            id: titleText
            anchors.left: parent.left
            anchors.right: extraHolder.left
            anchors.verticalCenter: parent.verticalCenter
            text: root.title
            font.pixelSize: root.__t.fontSizeLG
            font.weight: root.__t.fontWeightStrong
            lineHeightMode: Text.FixedHeight
            lineHeight: root.__t.fontSizeLG * root.__t.lineHeightLG
            color: root.__t.colorText
            elide: Text.ElideRight
        }
        Item {
            id: extraHolder
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: root.extra ? root.extra.implicitWidth : 0
            height: root.extra ? root.extra.implicitHeight : 0
            Component.onCompleted: root.__placeExtra()
        }
    }

    function __placeExtra() {
        if (root.extra) {
            root.extra.parent = extraHolder
            root.extra.anchors.centerIn = extraHolder
        }
    }
    onExtraChanged: __placeExtra()

    // ---- The grid.
    Item {
        id: grid
        y: header.visible ? header.height + root.__t.fontSizeSM * root.__t.lineHeightSM : 0
        width: parent.width
        height: rows.implicitHeight + (root.bordered ? 2 * root.__t.lineWidth : 0)

        // Bordered: the outer frame (colorSplit, borderRadiusLG).
        Rectangle {
            visible: root.bordered
            anchors.fill: parent
            radius: root.__t.borderRadiusLG
            color: "transparent"
            border.width: root.__t.lineWidth
            border.color: root.__t.colorSplit
            z: 2
        }

        Column {
            id: rows
            x: root.bordered ? root.__t.lineWidth : 0
            y: x
            width: parent.width - 2 * x

            Repeater {
                model: root.__rows
                delegate: Item {
                    id: rowItem
                    required property var modelData
                    required property int index
                    readonly property bool __firstRow: index === 0
                    readonly property bool __lastRow: index === root.__rows.length - 1
                    readonly property real __height: root.__vertical
                                                     ? labelRow.height + contentRow.height
                                                     : horizontalRow.height
                    width: rows.width
                    height: __height

                    // Horizontal: label and content side by side in each cell.
                    Item {
                        id: horizontalRow
                        visible: !root.__vertical
                        width: parent.width
                        height: {
                            let h = 0
                            for (let i = 0; i < cells.count; ++i) {
                                const c = cells.itemAt(i)
                                if (c)
                                    h = Math.max(h, c.implicitHeight)
                            }
                            return h
                        }

                        Repeater {
                            id: cells
                            model: root.__vertical ? [] : rowItem.modelData
                            delegate: DataDescriptionsCell {
                                required property var modelData
                                required property int index
                                readonly property var __geometry: root.__cellGeometry(modelData)
                                x: __geometry.x
                                width: __geometry.width
                                height: horizontalRow.height
                                token: root.__t
                                entry: modelData.entry
                                part: "item"
                                bordered: root.bordered
                                colon: root.colon
                                labelWidth: __geometry.labelWidth
                                padV: root.__padV
                                padH: root.__padH
                                gapV: root.__gapV
                                gapH: root.__gapH
                                firstRow: rowItem.__firstRow
                                lastRow: rowItem.__lastRow
                                firstInRow: index === 0
                                lastInRow: index === rowItem.modelData.length - 1
                            }
                        }
                    }

                    // Vertical: a label row above a content row.
                    Item {
                        id: labelRow
                        visible: root.__vertical
                        width: parent.width
                        height: {
                            let h = 0
                            for (let i = 0; i < labelCells.count; ++i) {
                                const c = labelCells.itemAt(i)
                                if (c)
                                    h = Math.max(h, c.implicitHeight)
                            }
                            return h
                        }
                        Repeater {
                            id: labelCells
                            model: root.__vertical ? rowItem.modelData : []
                            delegate: DataDescriptionsCell {
                                required property var modelData
                                required property int index
                                readonly property var __geometry: root.__cellGeometry(modelData)
                                x: __geometry.x
                                width: __geometry.width
                                height: labelRow.height
                                token: root.__t
                                entry: modelData.entry
                                part: "label"
                                bordered: root.bordered
                                colon: root.colon
                                padV: root.__padV
                                padH: root.__padH
                                gapV: root.__gapV
                                gapH: root.__gapH
                                firstRow: rowItem.__firstRow
                                lastRow: false
                                firstInRow: index === 0
                                lastInRow: index === rowItem.modelData.length - 1
                            }
                        }
                    }
                    Item {
                        id: contentRow
                        visible: root.__vertical
                        y: labelRow.height
                        width: parent.width
                        height: {
                            let h = 0
                            for (let i = 0; i < contentCells.count; ++i) {
                                const c = contentCells.itemAt(i)
                                if (c)
                                    h = Math.max(h, c.implicitHeight)
                            }
                            return h
                        }
                        Repeater {
                            id: contentCells
                            model: root.__vertical ? rowItem.modelData : []
                            delegate: DataDescriptionsCell {
                                required property var modelData
                                required property int index
                                readonly property var __geometry: root.__cellGeometry(modelData)
                                x: __geometry.x
                                width: __geometry.width
                                height: contentRow.height
                                token: root.__t
                                entry: modelData.entry
                                part: "content"
                                bordered: root.bordered
                                colon: root.colon
                                padV: root.__padV
                                padH: root.__padH
                                gapV: root.__gapV
                                gapH: root.__gapH
                                firstRow: false
                                lastRow: rowItem.__lastRow
                                firstInRow: index === 0
                                lastInRow: index === rowItem.modelData.length - 1
                            }
                        }
                    }
                }
            }
        }
    }
}
