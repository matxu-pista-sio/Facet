// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Table: sort cycling and comparators, filters (API and dropdown), pagination
// and the selection following its rows.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Ant

Item {
    id: root
    width: 800
    height: 700

    readonly property var people: [
        { name: "John Brown", age: 32, address: "New York No. 1 Lake Park" },
        { name: "Jim Green", age: 42, address: "London No. 1 Lake Park" },
        { name: "Joe Black", age: 28, address: "Sydney No. 1 Lake Park" },
        { name: "Jim Red", age: 36, address: "London No. 2 Lake Park" }
    ]
    readonly property var peopleColumns: [
        { title: "Name", key: "name", sorter: true },
        { title: "Age", key: "age", width: 120, sorter: (a, b) => a.age - b.age },
        { title: "Address", key: "address",
          filters: [ { text: "London", value: "London" }, { text: "New York", value: "New York" } ],
          onFilter: (value, row) => row.address.indexOf(value) === 0 }
    ]

    Table {
        id: table
        width: 700
        columns: root.peopleColumns
        rows: root.people
        rowSelection: true
        showSorterTooltip: false
    }
    SignalSpy { id: sortSpy; target: table; signalName: "sortChanged" }
    SignalSpy { id: filterSpy; target: table; signalName: "filterChanged" }

    Component {
        id: defaultsTable
        Table {
            width: 400
            rows: root.people
            columns: [
                { title: "Name", key: "name" },
                { title: "Age", key: "age", sorter: true, defaultSortOrder: "descend" },
                { title: "Address", key: "address", defaultFilteredValue: ["London"],
                  filters: [ { text: "London", value: "London" } ],
                  onFilter: (value, row) => row.address.indexOf(value) === 0 }
            ]
        }
    }

    TestCase {
        name: "Table"
        when: windowShown

        function init() {
            table.sort("", "")
            table.filteredValues = {}
            table.pagination = {}
            table.currentPage = 1
            table.pageSize = 10
            table.selectedRows = []
            sortSpy.clear()
            filterSpy.clear()
        }

        function names(list) {
            return (list ?? table.displayRows).map(entry => entry.row.name)
        }

        function test_sortCycle() {
            const header = findChild(table, "header:age")
            verify(header !== null, "age header")
            compare(names(), ["John Brown", "Jim Green", "Joe Black", "Jim Red"])
            mouseClick(header)
            compare(table.sortKey, "age")
            compare(table.sortOrder, "ascend")
            compare(names(), ["Joe Black", "John Brown", "Jim Red", "Jim Green"])
            mouseClick(header)
            compare(table.sortOrder, "descend")
            compare(names(), ["Jim Green", "Jim Red", "John Brown", "Joe Black"])
            mouseClick(header)
            compare(table.sortOrder, "")
            compare(names(), ["John Brown", "Jim Green", "Joe Black", "Jim Red"])
            compare(sortSpy.count, 3)
            compare(sortSpy.signalArguments[0][0], "age")
            compare(sortSpy.signalArguments[0][1], "ascend")
            compare(sortSpy.signalArguments[2][1], "")
            // rows keeps its order.
            compare(table.rows[0].name, "John Brown")
        }

        function test_sortByValue() {
            table.sort("name", "ascend")
            compare(names(), ["Jim Green", "Jim Red", "Joe Black", "John Brown"])
            table.sort("name", "descend")
            compare(names(), ["John Brown", "Joe Black", "Jim Red", "Jim Green"])
            // A click on another column starts with its first direction.
            mouseClick(findChild(table, "header:age"))
            compare(table.sortKey, "age")
            compare(table.sortOrder, "ascend")
        }

        function test_sortDirections() {
            table.columns = [
                { title: "Name", key: "name", sorter: true, sortDirections: ["descend"] },
                { title: "Age", key: "age" }
            ]
            wait(0)                              // let the old header delegates go
            const header = findChild(table, "header:name")
            waitForPolish(header.parent)         // the header row lays out the new cells
            mouseClick(header)
            compare(table.sortOrder, "descend")
            mouseClick(header)
            compare(table.sortOrder, "")
            table.columns = root.peopleColumns
        }

        function test_selectionFollowsRows() {
            table.selectedRows = [1]             // Jim Green
            table.sort("age", "descend")
            compare(table.displayRows[0].index, 1)
            compare(table.selectedRows, [1])
            verify(table.isSelected(1))
            table.setSelected(2, true)
            compare(table.selectedRows, [1, 2])
        }

        function test_filterApi() {
            table.currentPage = 2
            table.filter("address", ["London"])
            compare(names(), ["Jim Green", "Jim Red"])
            compare(table.currentPage, 1)
            table.filter("address", ["London", "New York"])
            compare(names(), ["John Brown", "Jim Green", "Jim Red"])
            table.filter("address", [])
            compare(table.displayRows.length, 4)
            compare(filterSpy.count, 0)          // only the user's changes are signalled
        }

        function test_filterDropdown() {
            const header = findChild(table, "header:address")
            const trigger = findChild(header, "filterTrigger")
            verify(trigger !== null, "filter trigger")
            verify(trigger.visible)
            mouseClick(trigger)
            const dropdown = findChild(trigger, "filterDropdown")
            verify(dropdown !== null, "dropdown")
            tryCompare(dropdown, "opened", true)
            const london = findChild(dropdown.contentItem, "filterOption:London")
            verify(london !== null, "London option")
            mouseClick(london)
            compare(dropdown.selection, ["London"])
            mouseClick(findChild(dropdown.contentItem, "filterOk"))
            tryCompare(dropdown, "visible", false)
            compare(filterSpy.count, 1)
            compare(filterSpy.signalArguments[0][0], "address")
            compare(filterSpy.signalArguments[0][1], ["London"])
            compare(names(), ["Jim Green", "Jim Red"])
            verify(header.filtered)

            // Reset clears the selection; closing applies it.
            mouseClick(trigger)
            tryCompare(dropdown, "opened", true)
            compare(dropdown.selection, ["London"])
            mouseClick(findChild(dropdown.contentItem, "filterReset"))
            compare(dropdown.selection, [])
            dropdown.close()
            tryCompare(dropdown, "visible", false)
            compare(filterSpy.count, 2)
            compare(table.displayRows.length, 4)
        }

        function test_pagination() {
            table.pagination = { pageSize: 3 }
            compare(table.pageSize, 3)
            compare(table.pageRows.length, 3)
            table.sort("age", "ascend")
            compare(names(table.pageRows), ["Joe Black", "John Brown", "Jim Red"])
            table.currentPage = 2
            compare(names(table.pageRows), ["Jim Green"])
            // The header checkbox selects the current page only.
            table.selectAll(true)
            compare(table.selectedRows, [1])
            table.currentPage = 1
            table.selectAll(true)
            compare(table.selectedRows, [0, 1, 2, 3])
            table.selectAll(false)
            compare(table.selectedRows, [1])
            // Out-of-range pages clamp.
            table.currentPage = 9
            compare(names(table.pageRows), ["Jim Green"])
            table.pagination = false
            compare(table.pageRows.length, 4)
        }

        function test_defaults() {
            const t = createTemporaryObject(defaultsTable, root)
            verify(t !== null)
            compare(t.sortKey, "age")
            compare(t.sortOrder, "descend")
            compare(t.filteredValues.address, ["London"])
            compare(t.displayRows.map(entry => entry.row.name), ["Jim Green", "Jim Red"])
        }
    }
}
