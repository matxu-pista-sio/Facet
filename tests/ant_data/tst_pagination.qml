// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Pagination: the size changer, the quick jumper, the total text and the
// default size changer above 50 items.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Ant

Item {
    id: root
    width: 900
    height: 300

    Pagination {
        id: pager
        y: 20
        total: 85
        showSizeChanger: true
        showQuickJumper: true
        showTotal: (total, range) => `${range[0]}-${range[1]} of ${total} items`
    }
    SignalSpy { id: changedSpy; target: pager; signalName: "changed" }
    SignalSpy { id: sizeSpy; target: pager; signalName: "showSizeChange" }

    Pagination { id: small; y: 100; total: 40 }
    Pagination { id: large; y: 160; total: 60 }
    Pagination { id: single; y: 220; total: 8; hideOnSinglePage: true }

    TestCase {
        name: "Pagination"
        when: windowShown

        function init() {
            pager.pageSize = 10
            pager.current = 1
            changedSpy.clear()
            sizeSpy.clear()
        }

        function test_total() {
            const total = findChild(pager, "totalText")
            verify(total !== null)
            compare(total.text, "1-10 of 85 items")
            pager.current = 9
            compare(total.text, "81-85 of 85 items")
        }

        function test_sizeChanger() {
            const changer = findChild(pager, "sizeChanger")
            verify(changer !== null)
            verify(changer.visible)
            compare(changer.count, 4)
            compare(changer.currentText, "10 / page")
            pager.current = 9
            changer.activated(2)                 // 50 / page: 2 pages, so page 9 becomes 2
            compare(pager.pageSize, 50)
            compare(pager.current, 2)
            compare(sizeSpy.count, 1)
            compare(sizeSpy.signalArguments[0][0], 9)
            compare(sizeSpy.signalArguments[0][1], 50)
            compare(changedSpy.count, 1)
            compare(changedSpy.signalArguments[0][0], 2)
            compare(changedSpy.signalArguments[0][1], 50)
            compare(changer.currentText, "50 / page")
            // A page size that is not an option is added to the list.
            pager.pageSize = 30
            compare(changer.count, 5)
            compare(changer.currentText, "30 / page")
        }

        function test_quickJumper() {
            const input = findChild(pager, "quickJumper")
            verify(input !== null)
            verify(input.visible)
            mouseClick(input)
            keyClick(Qt.Key_5)
            keyClick(Qt.Key_Return)
            compare(pager.current, 5)
            compare(input.text, "")
            compare(changedSpy.count, 1)
            // Past the last page: the last page.
            keyClick(Qt.Key_4)
            keyClick(Qt.Key_2)
            keyClick(Qt.Key_Return)
            compare(pager.current, 9)
        }

        function test_defaults() {
            verify(!findChild(small, "sizeChanger").visible)
            verify(findChild(large, "sizeChanger").visible)
            // The jumper needs more than one page.
            verify(!findChild(small, "quickJumper").visible)
            compare(single.implicitHeight, 0)
        }
    }
}
