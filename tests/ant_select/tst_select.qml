// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Select: opening, choosing, multiple / tags modes, search, keyboard, clear
// and tag limits.
import QtQuick
import QtTest
import Facet.Ant

Item {
    id: root
    width: 800
    height: 600

    readonly property var people: [
        { label: "Jack", value: "jack" },
        { label: "Lucy", value: "lucy" },
        { label: "Tom", value: "tom", disabled: true },
        { label: "Amy", value: "amy" }
    ]

    Component {
        id: selectComponent
        Select {
            x: 20
            y: 20
            width: 240
            options: root.people
        }
    }

    SignalSpy { id: changedSpy; signalName: "changed" }
    SignalSpy { id: clearedSpy; signalName: "cleared" }
    SignalSpy { id: searchedSpy; signalName: "searched" }

    TestCase {
        name: "Select"
        when: windowShown

        function createSelect(props) {
            const select = createTemporaryObject(selectComponent, root, props || {})
            verify(select)
            changedSpy.clear()
            changedSpy.target = select
            clearedSpy.clear()
            clearedSpy.target = select
            searchedSpy.clear()
            searchedSpy.target = select
            return select
        }

        // Center of dropdown row `i`, in the select's coordinates.
        function rowY(select, i) {
            return select.height + 4 + 4 + i * 32 + 16
        }

        function openByClick(select) {
            mouseClick(select, 30, select.height / 2)
            tryCompare(select.popup, "opened", true)
        }

        function test_singleChoose() {
            const select = createSelect({ placeholder: "Pick" })
            compare(select.value, undefined)
            openByClick(select)
            compare(select.open, true)
            compare(select.__rows.length, 4)
            mouseClick(select, 40, rowY(select, 1))
            compare(select.value, "lucy")
            compare(changedSpy.count, 1)
            compare(changedSpy.signalArguments[0][0], "lucy")
            compare(changedSpy.signalArguments[0][1].label, "Lucy")
            tryCompare(select.popup, "visible", false)
            compare(select.open, false)
        }

        function test_disabledOptionIgnored() {
            const select = createSelect({ value: "jack" })
            openByClick(select)
            mouseClick(select, 40, rowY(select, 2))
            compare(select.value, "jack")
            compare(changedSpy.count, 0)
        }

        function test_keyboardSingle() {
            const select = createSelect()
            select.forceActiveFocus()
            verify(select.activeFocus)
            keyClick(Qt.Key_Down)
            tryCompare(select.popup, "visible", true)
            compare(select.__activeRow, 0)
            keyClick(Qt.Key_Down)
            compare(select.__activeRow, 1)
            keyClick(Qt.Key_Down)       // Tom is disabled: skipped
            compare(select.__activeRow, 3)
            keyClick(Qt.Key_Down)       // wraps around
            compare(select.__activeRow, 0)
            keyClick(Qt.Key_Up)
            compare(select.__activeRow, 3)
            keyClick(Qt.Key_Return)
            compare(select.value, "amy")
            tryCompare(select.popup, "visible", false)
            keyClick(Qt.Key_Space)
            tryCompare(select.popup, "visible", true)
            compare(select.__activeRow, 3)  // opens on the selected option
            keyClick(Qt.Key_Escape)
            tryCompare(select.popup, "visible", false)
        }

        function test_multipleToggle() {
            const select = createSelect({ mode: "multiple" })
            compare(select.value, undefined)
            openByClick(select)
            mouseClick(select, 40, rowY(select, 0))
            mouseClick(select, 40, rowY(select, 3))
            compare(select.value, ["jack", "amy"])
            verify(select.popup.visible)          // stays open
            mouseClick(select, 40, rowY(select, 0))
            compare(select.value, ["amy"])
            compare(changedSpy.count, 3)
            compare(select.__tagModel.length, 1)
        }

        function test_searchFilters() {
            const select = createSelect({ mode: "multiple" })
            openByClick(select)
            keyClick(Qt.Key_M)
            compare(select.searchValue, "m")
            compare(searchedSpy.count, 1)
            // antd filters on the value by default: "tom" and "amy".
            compare(select.__rows.map(r => r.value), ["tom", "amy"])
            compare(select.__activeRow, 1)        // the first enabled option
            keyClick(Qt.Key_Return)
            compare(select.value, ["amy"])
            compare(select.searchValue, "")       // autoClearSearchValue
        }

        function test_filterByLabelAndGroups() {
            const select = createSelect({
                showSearch: true,
                optionFilterProp: "label",
                options: [ { label: "Manager", options: [ { label: "Jack", value: 1 }, { label: "Lucy", value: 2 } ] },
                           { label: "Engineer", options: [ { label: "Chloe", value: 3 } ] } ]
            })
            compare(select.__rows.length, 5)
            openByClick(select)
            keyClick(Qt.Key_L)
            keyClick(Qt.Key_U)
            compare(select.__rows.length, 2)
            compare(select.__rows[0].kind, "group")
            compare(select.__rows[1].value, 2)
            keyClick(Qt.Key_Return)
            compare(select.value, 2)
        }

        function test_customFilter() {
            const select = createSelect({ showSearch: true, filterOption: (input, option) => option.label.endsWith(input) })
            openByClick(select)
            keyClick(Qt.Key_Y)
            compare(select.__rows.map(r => r.value), ["lucy", "amy"])
        }

        function test_backspaceRemovesLastTag() {
            const select = createSelect({ mode: "multiple", value: ["jack", "lucy"] })
            openByClick(select)
            keyClick(Qt.Key_Backspace)
            compare(select.value, ["jack"])
        }

        function test_tagsMode() {
            const select = createSelect({ mode: "tags", tokenSeparators: [","] })
            openByClick(select)
            keyClick(Qt.Key_Z)
            compare(select.__rows[0].create, true)
            compare(select.__rows[0].value, "z")
            keyClick(Qt.Key_Return)
            compare(select.value, ["z"])
            // The custom value is offered as an option too.
            compare(select.__rows[select.__rows.length - 1].value, "z")
            keyClick(Qt.Key_X)
            keyClick(Qt.Key_Comma)
            compare(select.value, ["z", "x"])
            compare(select.searchValue, "")
        }

        function test_maxCount() {
            const select = createSelect({ mode: "multiple", maxCount: 1, value: ["jack"] })
            openByClick(select)
            verify(select.__maxReached)
            mouseClick(select, 40, rowY(select, 1))
            compare(select.value, ["jack"])
            mouseClick(select, 40, rowY(select, 0))   // deselecting still works
            compare(select.value, [])
        }

        function test_maxTagCount() {
            const select = createSelect({ mode: "multiple", maxTagCount: 1, value: ["jack", "lucy", "amy"] })
            compare(select.__tagModel.length, 2)
            compare(select.__tagModel[1].label, "+ 2 ...")
            select.maxTagPlaceholder = omitted => omitted.map(o => o.label).join("|")
            compare(select.__tagModel[1].label, "Lucy|Amy")
            select.maxTagCount = "responsive"
            verify(select.__responsiveCount >= 1)
        }

        function test_clear() {
            const select = createSelect({ value: "jack", allowClear: true })
            mouseMove(select, 30, select.height / 2)
            tryCompare(select, "__clearVisible", true)
            wait(250)     // the clear icon fades in
            mouseClick(select, select.width - 12 - 6, select.height / 2)
            compare(select.value, undefined)
            compare(clearedSpy.count, 1)
            compare(changedSpy.count, 1)
        }

        function test_removeTagButton() {
            const select = createSelect({ mode: "multiple", value: ["jack", "lucy"] })
            // The first tag starts 4px in; its 10px remove icon ends 5px
            // (padding + border) before the tag's end.
            const x = 4 + select.__tagWidth("Jack", true) - 5 - 5
            mouseClick(select, x, select.height / 2)
            compare(select.value, ["lucy"])
            verify(!select.popup.visible)
        }
    }
}
