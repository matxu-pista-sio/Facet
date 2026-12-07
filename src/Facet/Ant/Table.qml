// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Table for plain JS data: a header row, a scrolling body, and optional
// selection column, title, footer and empty state.
//
//     Table {
//         columns: [
//             { title: "Name", key: "name", width: 160 },
//             { title: "Age", key: "age", width: 80, align: "right" },
//             { title: "Address", key: "address" },                   // shares the rest
//             { title: "Tags", key: "tags", render: (value, row, index) => value.join(", ") }
//         ]
//         rows: [ { name: "John Brown", age: 32, address: "New York No. 1 Lake Park", tags: ["nice"] } ]
//         rowSelection: true            // checkbox column; read selectedRows (row indexes)
//         bordered: true
//         size: "middle"                // "large" (default), "middle" or "small"
//         title: "Users"
//         footer: "3 users"
//         onRowClicked: (index, row) => console.log(row.name)
//     }
//
// Columns with a `width` keep it; the others share the remaining width.
// Give the Table a height smaller than its content to scroll the body
// under a fixed header. Ant.size Small sets size "small" by default.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Facet.Ant

Item {
    id: root

    // [{ title, key (or dataIndex), width, align: "left" | "center" | "right", render(value, row, index) }]
    property var columns: []
    // The rows: an array of plain objects, read by each column's key.
    property var rows: []
    property bool bordered: false
    property string size: Ant.size === Ant.Small ? "small" : "large"
    property bool rowSelection: false
    // Indexes of the selected rows (with rowSelection).
    property var selectedRows: []
    property string title
    property string footer
    property string emptyText: qsTr("No data")

    signal rowClicked(int index, var row)

    readonly property AntToken __t: Ant.token
    property int __hoveredRow: -1
    readonly property real __padV: size === "large" ? __t.padding : size === "middle" ? __t.paddingSM : __t.paddingXS
    readonly property real __padH: size === "large" ? __t.padding : __t.paddingXS
    readonly property real __rowHeight: 2 * __padV + __t.fontHeight + __t.lineWidth
    // selectionColumnWidth (controlHeight), plus the padding in bordered tables.
    readonly property real __selectionWidth: !rowSelection ? 0
                                           : bordered ? __t.controlHeight + 2 * __t.paddingXS : __t.controlHeight
    readonly property int __cellCount: (columns ? columns.length : 0) + (rowSelection ? 1 : 0)
    readonly property var __widths: {
        const cols = root.columns || []
        let fixed = 0
        let flexible = 0
        for (const c of cols) {
            if (c.width > 0)
                fixed += c.width
            else
                ++flexible
        }
        const share = flexible > 0 ? Math.max(0, (root.width - root.__selectionWidth - fixed) / flexible) : 0
        return cols.map(c => c.width > 0 ? c.width : share)
    }
    readonly property int __selectedCount: {
        let n = 0
        for (let i = 0; i < (root.rows ? root.rows.length : 0); ++i)
            if (root.selectedRows.indexOf(i) >= 0)
                ++n
        return n
    }

    implicitWidth: __selectionWidth + (columns || []).reduce((sum, c) => sum + (c.width > 0 ? c.width : 160), 0)
    implicitHeight: layout.implicitHeight

    function isSelected(index: int): bool {
        return root.selectedRows.indexOf(index) >= 0
    }
    function setSelected(index: int, selected: bool) {
        const next = root.selectedRows.filter(i => i !== index)
        if (selected)
            next.push(index)
        next.sort((a, b) => a - b)
        root.selectedRows = next
    }
    function selectAll(selected: bool) {
        root.selectedRows = selected ? root.rows.map((_, i) => i) : []
    }
    function cellText(column: var, row: var, index: int): string {
        const key = column.key ?? column.dataIndex
        const value = row ? row[key] : undefined
        if (typeof column.render === "function")
            return String(column.render(value, row, index))
        return value === undefined || value === null ? "" : String(value)
    }
    function __alignment(column: var): int {
        return column.align === "right" ? Text.AlignRight
             : column.align === "center" ? Text.AlignHCenter : Text.AlignLeft
    }

    ColumnLayout {
        id: layout
        anchors.fill: parent
        spacing: 0

        // ---- Title: padded text above the table (bordered: framed on three sides).
        Item {
            visible: root.title.length > 0
            Layout.fillWidth: true
            implicitHeight: 2 * root.__padV + root.__t.fontHeight

            Rectangle {
                anchors.fill: parent
                topLeftRadius: root.__t.borderRadiusLG
                topRightRadius: root.__t.borderRadiusLG
                color: root.__t.colorBgContainer
            }
            Item {
                visible: root.bordered
                anchors.fill: parent
                clip: true
                Rectangle {
                    width: parent.width
                    height: parent.height + 2 * root.__t.borderRadiusLG
                    radius: root.__t.borderRadiusLG
                    color: "transparent"
                    border.width: root.__t.lineWidth
                    border.color: root.__t.colorBorderSecondary
                }
            }
            Text {
                anchors.fill: parent
                anchors.leftMargin: root.__padH
                anchors.rightMargin: root.__padH
                verticalAlignment: Text.AlignVCenter
                text: root.title
                font.pixelSize: root.__t.fontSize
                color: root.__t.colorText
                elide: Text.ElideRight
            }
        }

        // ---- Header row.
        Row {
            id: headerRow
            Layout.fillWidth: true

            // Selection header: select all / none.
            Item {
                visible: root.rowSelection
                width: root.__selectionWidth
                height: root.__rowHeight
                DataCell {
                    anchors.fill: parent
                    token: root.__t
                    header: true
                    column: 0
                    columns: root.__cellCount
                    bordered: root.bordered
                    rounded: root.title.length === 0
                    split: false
                }
                CheckBox {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -root.__t.lineWidth / 2
                    checkable: false
                    enabled: root.rows.length > 0
                    checkState: root.__selectedCount === 0 ? Qt.Unchecked
                              : root.__selectedCount === root.rows.length ? Qt.Checked : Qt.PartiallyChecked
                    onClicked: root.selectAll(root.__selectedCount < root.rows.length)
                }
            }

            Repeater {
                model: root.columns
                delegate: Item {
                    id: headerCell
                    required property var modelData
                    required property int index
                    width: root.__widths[index] ?? 0
                    height: root.__rowHeight

                    DataCell {
                        anchors.fill: parent
                        token: root.__t
                        header: true
                        column: headerCell.index + (root.rowSelection ? 1 : 0)
                        columns: root.__cellCount
                        bordered: root.bordered
                        rounded: root.title.length === 0
                    }
                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: root.__padH
                        anchors.rightMargin: root.__padH
                        anchors.bottomMargin: root.__t.lineWidth
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: root.__alignment(headerCell.modelData)
                        text: headerCell.modelData.title ?? ""
                        font.pixelSize: root.__t.fontSize
                        font.weight: root.__t.fontWeightStrong
                        color: root.__t.colorTextHeading
                        elide: Text.ElideRight
                    }
                }
            }
        }

        // ---- Body.
        ListView {
            id: body
            visible: root.rows.length > 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: contentHeight
            clip: true
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            model: root.rows

            delegate: Item {
                id: rowItem
                required property var modelData
                required property int index
                width: ListView.view.width
                height: root.__rowHeight

                readonly property bool __selected: root.isSelected(index)
                readonly property bool __hovered: root.__hoveredRow === index

                HoverHandler {
                    onHoveredChanged: {
                        if (hovered)
                            root.__hoveredRow = rowItem.index
                        else if (root.__hoveredRow === rowItem.index)
                            root.__hoveredRow = -1
                    }
                }
                TapHandler {
                    onTapped: root.rowClicked(rowItem.index, rowItem.modelData)
                }

                Row {
                    Item {
                        visible: root.rowSelection
                        width: root.__selectionWidth
                        height: root.__rowHeight
                        DataCell {
                            anchors.fill: parent
                            token: root.__t
                            row: rowItem.index
                            column: 0
                            columns: root.__cellCount
                            bordered: root.bordered
                            hovered: rowItem.__hovered
                            selected: rowItem.__selected
                        }
                        CheckBox {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: -root.__t.lineWidth / 2
                            checkable: false
                            checked: rowItem.__selected
                            onClicked: root.setSelected(rowItem.index, !rowItem.__selected)
                        }
                    }

                    Repeater {
                        model: root.columns
                        delegate: Item {
                            id: cell
                            required property var modelData
                            required property int index
                            width: root.__widths[index] ?? 0
                            height: root.__rowHeight

                            DataCell {
                                anchors.fill: parent
                                token: root.__t
                                row: rowItem.index
                                column: cell.index + (root.rowSelection ? 1 : 0)
                                columns: root.__cellCount
                                bordered: root.bordered
                                hovered: rowItem.__hovered
                                selected: rowItem.__selected
                            }
                            Text {
                                anchors.fill: parent
                                anchors.leftMargin: root.__padH
                                anchors.rightMargin: root.__padH
                                anchors.bottomMargin: root.__t.lineWidth
                                verticalAlignment: Text.AlignVCenter
                                horizontalAlignment: root.__alignment(cell.modelData)
                                text: root.cellText(cell.modelData, rowItem.modelData, rowItem.index)
                                font.pixelSize: root.__t.fontSize
                                color: root.__t.colorText
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }

        // ---- Empty state: one cell across the table.
        Item {
            visible: root.rows.length === 0
            Layout.fillWidth: true
            implicitHeight: empty.implicitHeight + 2 * root.__padV + root.__t.lineWidth

            Rectangle {
                anchors.fill: parent
                color: root.__t.colorBgContainer
            }
            DataEmpty {
                id: empty
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -root.__t.lineWidth / 2
                token: root.__t
                description: root.emptyText
            }
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: root.__t.lineWidth
                color: root.__t.colorBorderSecondary
            }
            Rectangle {
                visible: root.bordered
                width: root.__t.lineWidth
                height: parent.height
                color: root.__t.colorBorderSecondary
            }
            Rectangle {
                visible: root.bordered
                anchors.right: parent.right
                width: root.__t.lineWidth
                height: parent.height
                color: root.__t.colorBorderSecondary
            }
        }

        // ---- Footer: footerBg, rounded bottom corners (bordered: framed).
        Item {
            visible: root.footer.length > 0
            Layout.fillWidth: true
            implicitHeight: 2 * root.__padV + root.__t.fontHeight

            Rectangle {
                anchors.fill: parent
                bottomLeftRadius: root.__t.borderRadiusLG
                bottomRightRadius: root.__t.borderRadiusLG
                color: Qt.tint(root.__t.colorBgContainer, root.__t.colorFillAlter)
            }
            Item {
                visible: root.bordered
                anchors.fill: parent
                clip: true
                Rectangle {
                    y: -2 * root.__t.borderRadiusLG
                    width: parent.width
                    height: parent.height + 2 * root.__t.borderRadiusLG
                    radius: root.__t.borderRadiusLG
                    color: "transparent"
                    border.width: root.__t.lineWidth
                    border.color: root.__t.colorBorderSecondary
                }
            }
            Text {
                anchors.fill: parent
                anchors.leftMargin: root.__padH
                anchors.rightMargin: root.__padH
                verticalAlignment: Text.AlignVCenter
                text: root.footer
                font.pixelSize: root.__t.fontSize
                color: root.__t.colorTextHeading
                elide: Text.ElideRight
            }
        }
    }
}
