// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Checkable trees: antd's check conduction through the model, checkStrictly,
// and the showLine guides.
import QtQuick
import QtQuick.Controls
import Qt.labs.qmlmodels
import QtTest
import Facet.Ant

Item {
    id: root
    width: 400
    height: 400

    TreeModel {
        id: treeModel
        TableModelColumn { display: "name"; checkState: "checked" }
        rows: [
            { name: "parent", checked: Qt.Unchecked, rows: [
                { name: "child A", checked: Qt.Unchecked, rows: [
                    { name: "leaf A1", checked: Qt.Unchecked },
                    { name: "leaf A2", checked: Qt.Unchecked } ] },
                { name: "child B", checked: Qt.Unchecked, rows: [
                    { name: "leaf B1", checked: Qt.Unchecked } ] } ] }
        ]
    }

    TreeView {
        id: tree
        property bool checkable: true
        property bool checkStrictly: false
        property bool showLine: true
        anchors.fill: parent
        columnWidthProvider: () => tree.width
        model: treeModel
        delegate: TreeViewDelegate { }
        Component.onCompleted: expandRecursively()
    }

    TestCase {
        name: "TreeCheck"
        when: windowShown

        // Rows once expanded: 0 parent, 1 child A, 2 leaf A1, 3 leaf A2, 4 child B, 5 leaf B1.
        function stateAt(row) {
            return Number(treeModel.data(tree.modelIndex(Qt.point(0, row)), Qt.CheckStateRole))
        }
        function states() {
            const list = []
            for (let r = 0; r < 6; ++r)
                list.push(stateAt(r))
            return list
        }
        function clickCheck(row) {
            const item = tree.itemAtCell(Qt.point(0, row))
            verify(item !== null, "row " + row)
            const box = findChild(item, "treeCheckBox")
            verify(box !== null && box.visible, "checkbox of row " + row)
            mouseClick(box)
        }
        function init() {
            tree.checkStrictly = false
            for (let r = 0; r < 6; ++r)
                treeModel.setData(tree.modelIndex(Qt.point(0, r)), Qt.Unchecked, Qt.CheckStateRole)
        }

        function test_conductUp() {
            tryCompare(tree, "rows", 6)
            clickCheck(2)
            compare(states(), [Qt.PartiallyChecked, Qt.PartiallyChecked, Qt.Checked, Qt.Unchecked,
                               Qt.Unchecked, Qt.Unchecked])
            clickCheck(3)
            compare(states(), [Qt.PartiallyChecked, Qt.Checked, Qt.Checked, Qt.Checked,
                               Qt.Unchecked, Qt.Unchecked])
            clickCheck(5)
            compare(states(), [Qt.Checked, Qt.Checked, Qt.Checked, Qt.Checked, Qt.Checked, Qt.Checked])
        }

        function test_conductDown() {
            tryCompare(tree, "rows", 6)
            clickCheck(1)
            compare(states(), [Qt.PartiallyChecked, Qt.Checked, Qt.Checked, Qt.Checked,
                               Qt.Unchecked, Qt.Unchecked])
            // A partially checked node becomes checked, with all its descendants.
            clickCheck(0)
            compare(states(), [Qt.Checked, Qt.Checked, Qt.Checked, Qt.Checked, Qt.Checked, Qt.Checked])
            clickCheck(0)
            compare(states(), [Qt.Unchecked, Qt.Unchecked, Qt.Unchecked, Qt.Unchecked,
                               Qt.Unchecked, Qt.Unchecked])
        }

        function test_checkStrictly() {
            tryCompare(tree, "rows", 6)
            tree.checkStrictly = true
            clickCheck(1)
            compare(states(), [Qt.Unchecked, Qt.Checked, Qt.Unchecked, Qt.Unchecked,
                               Qt.Unchecked, Qt.Unchecked])
        }

        function test_showLineGuides() {
            tryCompare(tree, "rows", 6)
            const leafA1 = tree.itemAtCell(Qt.point(0, 2))
            const leafA2 = tree.itemAtCell(Qt.point(0, 3))
            const leafB1 = tree.itemAtCell(Qt.point(0, 5))
            // Level 0: "parent" is the last root; level 1: "child A" has a sibling below.
            compare(leafA1.__guides, [false, true])
            verify(!leafA1.__lastChild)
            verify(leafA2.__lastChild)
            compare(leafB1.__guides, [false, false])
        }
    }
}
