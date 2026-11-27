// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint HTMLTable: a small, non-virtualized table whose columns size to
// their content, like an HTML <table> (spec section 31).
//
//     HtmlTable {
//         columns: ["Project", "Stack", "Contributors"]
//         rows: [
//             ["Blueprint", "JS, React", 268],
//             ["TSLint", "TypeScript", 403]
//         ]
//         striped: true
//         interactive: true
//         onRowClicked: row => console.log("clicked", row)
//     }
//
// A row can also be an object keyed by column title. For large or editable
// data use TableView + HorizontalHeaderView, which this style draws the same.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Facet.Blueprint

Item {
    id: root

    // Column titles.
    property list<string> columns
    // Row data: arrays (one value per column) or objects keyed by column title.
    property var rows: []
    // Alternate row shading.
    property bool striped
    // Vertical lines between columns.
    property bool bordered
    // 30px rows instead of 40px.
    property bool compact
    // Row hover highlight, pointer cursor and rowClicked().
    property bool interactive

    readonly property int hoveredRow: __hoveredRow
    property int __hoveredRow: -1

    signal rowClicked(int row)

    function cellText(row: int, column: int): string {
        const r = rows[row]
        const v = Array.isArray(r) ? r[column] : r[columns[column]]
        return v === undefined || v === null ? "" : String(v)
    }

    implicitWidth: grid.implicitWidth
    implicitHeight: grid.implicitHeight

    component Cell: Item {
        id: cell

        property int row: -1
        property int column
        property bool header
        property string text

        Layout.fillWidth: true
        implicitWidth: label.implicitWidth + 22
        implicitHeight: Math.max(root.compact ? 30 : 40, label.implicitHeight + (root.compact ? 12 : 22))

        DataCell {
            anchors.fill: parent
            dark: cell.Blueprint.dark
            header: cell.header
            row: cell.row
            column: cell.column
            bordered: root.bordered
            striped: root.striped
            rowHovered: root.interactive && !cell.header && root.__hoveredRow === cell.row
        }
        Text {
            id: label
            x: 11
            width: parent.width - 22
            anchors.verticalCenter: parent.verticalCenter
            text: cell.text
            font.pixelSize: Tokens.fontSize
            font.weight: cell.header ? Font.DemiBold : Font.Normal
            color: Tokens.of(cell.Blueprint.dark).text
            elide: Text.ElideRight
        }
        HoverHandler {
            enabled: root.interactive && !cell.header
            cursorShape: Qt.PointingHandCursor
            onHoveredChanged: {
                if (hovered)
                    root.__hoveredRow = cell.row
                else if (root.__hoveredRow === cell.row)
                    root.__hoveredRow = -1
            }
        }
        TapHandler {
            enabled: root.interactive && !cell.header
            onTapped: root.rowClicked(cell.row)
        }
    }

    GridLayout {
        id: grid
        width: root.width
        columns: Math.max(1, root.columns.length)
        columnSpacing: 0
        rowSpacing: 0

        Repeater {
            model: root.columns
            delegate: Cell {
                required property int index
                required property string modelData
                header: true
                column: index
                text: modelData
            }
        }
        Repeater {
            model: root.rows.length * root.columns.length
            delegate: Cell {
                required property int index
                row: Math.floor(index / root.columns.length)
                column: index % root.columns.length
                text: root.cellText(row, column)
            }
        }
    }
}
