// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// SelectionRectangle: dragging over a TableView selects cells and shows the
// style's handles.
import QtQuick
import QtQuick.Controls
import Qt.labs.qmlmodels
import QtTest
import Facet.Ant

Item {
    id: root
    width: 500
    height: 300

    TableView {
        id: table
        anchors.fill: parent
        columnWidthProvider: () => 120
        rowHeightProvider: () => 40
        selectionModel: ItemSelectionModel { }
        model: TableModel {
            TableModelColumn { display: "a" }
            TableModelColumn { display: "b" }
            TableModelColumn { display: "c" }
            rows: [ { a: "1", b: "2", c: "3" }, { a: "4", b: "5", c: "6" }, { a: "7", b: "8", c: "9" } ]
        }
        delegate: TableViewDelegate { }

        SelectionRectangle {
            id: selection
            target: table
            selectionMode: SelectionRectangle.Drag
        }
    }

    TestCase {
        name: "SelectionRectangle"
        when: windowShown

        function test_dragSelects() {
            verify(selection.topLeftHandle !== null)
            verify(selection.bottomRightHandle !== null)
            mouseDrag(table, 20, 20, 200, 60)
            tryVerify(() => table.selectionModel.hasSelection)
            verify(table.selectionModel.isSelected(table.index(0, 0)))
            verify(table.selectionModel.isSelected(table.index(1, 1)))
            tryVerify(() => selection.active)
        }
    }
}
