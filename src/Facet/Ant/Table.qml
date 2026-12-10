// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Table for plain JS data: a header row with sorters, a scrolling body,
// and optional selection column, title, footer and empty state.
//
//     Table {
//         columns: [
//             { title: "Name", key: "name", width: 160, sorter: true, defaultSortOrder: "ascend" },
//             { title: "Age", key: "age", width: 80, align: "right", sorter: (a, b) => a.age - b.age },
//             { title: "Address", key: "address" },                   // shares the rest
//             { title: "Tags", key: "tags", render: (value, row, index) => value.join(", ") }
//         ]
//         rows: [ { name: "John Brown", age: 32, address: "New York No. 1 Lake Park", tags: ["nice"] } ]
//         rowSelection: true            // checkbox column; read selectedRows
//         bordered: true
//         size: "middle"                // "large" (default), "middle" or "small"
//         title: "Users"
//         footer: "3 users"
//         onRowClicked: (index, row) => console.log(row.name)
//         onSortChanged: (key, order) => console.log(key, order)
//         pagination: { pageSize: 5 }   // false: no pager
//     }
//
// Columns with a `width` keep it; the others share the remaining width.
// Give the Table a height smaller than its content to scroll the body
// under a fixed header. Ant.size Small sets size "small" by default.
//
// Pagination: like antd, the Table pages its rows by default, 10 per page,
// with a Pagination 16px below it on the right (small for "small" and
// "middle" tables); it is hidden while there are no rows. `pagination`
// takes false or { pageSize, current, showSizeChanger, pageSizeOptions,
// showQuickJumper, showTotal, simple, hideOnSinglePage, size, position:
// "bottomRight" | "bottomCenter" | "bottomLeft" | "topRight" | ... }.
// currentPage and pageSize hold the current page; pageChanged(page,
// pageSize) reports the user's changes.
//
// Sorting: a column with `sorter: true` sorts by its values (numbers
// numerically, the rest as text); `sorter: (a, b) => ...` compares two rows
// for the ascending order (antd's `sorter` / `sorter.compare`). Clicking a
// sortable header cycles through `sortDirections` (column or Table,
// ["ascend", "descend"] by default) and back to unsorted. The column's
// `sortOrder` or `defaultSortOrder` gives the initial order; sortKey /
// sortOrder hold the current one and can be set. Sorting works on a copy:
// `rows` keeps its order.
//
// Filtering: a column with `filters: [{ text, value }]` gets antd's filter
// trigger and dropdown (radios with `filterMultiple: false`); a row stays
// when `onFilter(value, row)` is true for one of the selected values. As in
// antd, columns without onFilter only report the selection (filterChanged)
// so the application can filter. `filteredValue` (wins) or
// `defaultFilteredValue` give the initial selection; filteredValues holds
// the applied ones ({ key: [values] }). Applying a filter goes back to
// page 1.
//
// `index` arguments (render, rowClicked) and selectedRows are indexes into
// `rows`, so the selection stays with its rows when they are sorted,
// filtered or paged.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Facet.Ant

Item {
    id: root

    // [{ title, key (or dataIndex), width, align: "left" | "center" | "right",
    //    render(value, row, index), sorter, sortOrder, defaultSortOrder, sortDirections,
    //    filters, onFilter(value, row), filterMultiple, filteredValue, defaultFilteredValue }]
    property var columns: []
    // The rows: an array of plain objects, read by each column's key.
    property var rows: []
    property bool bordered: false
    property string size: Ant.size === Ant.Small ? "small" : "large"
    property bool rowSelection: false
    // Indexes into `rows` of the selected rows (with rowSelection).
    property var selectedRows: []
    property string title
    property string footer
    property string emptyText: qsTr("No data")

    // The sorted column's key and its order: "ascend", "descend" or "" (none).
    property string sortKey
    property string sortOrder
    // The orders a click cycles through (a column's sortDirections wins).
    property var sortDirections: ["ascend", "descend"]
    // Show "Click to sort ascending" (...) over sortable headers.
    property bool showSorterTooltip: true

    // The applied filters: { key: [values] }.
    property var filteredValues: ({})

    // false, or the Pagination settings (see above).
    property var pagination: ({})
    // The current page and page size; a new `pagination` with `current` or
    // `pageSize` sets them again.
    property int currentPage: 1
    property int pageSize: 10

    // The rows as shown, filtered and sorted: [{ row, index }] (index into `rows`).
    readonly property var displayRows: {
        const source = root.rows || []
        const filters = root.__activeFilters
        const list = []
        for (let i = 0; i < source.length; ++i) {
            const row = source[i]
            if (filters.every(f => f.values.some(v => f.test(v, row))))
                list.push({ row: row, index: i })
        }
        const column = root.__columnOf(root.sortKey)
        if (column && root.sortOrder.length > 0 && root.__sortable(column)) {
            const sign = root.sortOrder === "descend" ? -1 : 1
            list.sort((a, b) => sign * root.__compare(column, a.row, b.row))
        }
        return list
    }
    // The rows on the current page (all of displayRows without pagination).
    readonly property var pageRows: !__paginated ? displayRows
        : displayRows.slice((__page - 1) * pageSize, __page * pageSize)

    signal rowClicked(int index, var row)
    // The user changed the sort order ("" when sorting was cancelled).
    signal sortChanged(string key, string order)
    // The user changed the page or the page size.
    signal pageChanged(int page, int pageSize)
    // The user applied a column's filter (an empty list clears it).
    signal filterChanged(string key, var values)

    readonly property AntToken __t: Ant.token
    property int __hoveredRow: -1
    readonly property real __padV: size === "large" ? __t.padding : size === "middle" ? __t.paddingSM : __t.paddingXS
    readonly property real __padH: size === "large" ? __t.padding : __t.paddingXS
    readonly property real __rowHeight: 2 * __padV + __t.fontHeight + __t.lineWidth
    // selectionColumnWidth (controlHeight), plus the padding in bordered tables.
    readonly property real __selectionWidth: !rowSelection ? 0
                                           : bordered ? __t.controlHeight + 2 * __t.paddingXS : __t.controlHeight
    readonly property int __cellCount: (columns ? columns.length : 0) + (rowSelection ? 1 : 0)
    // The applied filters of the columns with onFilter: [{ test, values }].
    readonly property var __activeFilters: {
        const list = []
        for (const c of root.columns || []) {
            const values = root.filteredValues[root.__keyOf(c)]
            if (typeof c.onFilter === "function" && root.__isList(values) && values.length > 0)
                list.push({ test: c.onFilter, values: Array.from(values) })
        }
        return list
    }
    readonly property bool __paginated: pagination !== false && pagination !== null && pagination !== undefined
    readonly property int __pageCount: Math.max(1, Math.ceil(displayRows.length / Math.max(1, pageSize)))
    readonly property int __page: Math.min(Math.max(1, currentPage), __pageCount)
    // "bottomRight" by default; antd also accepts an array of positions.
    readonly property string __pagerPosition: {
        if (!root.__paginated)
            return "none"
        const p = root.pagination.position ?? root.pagination.placement
        const first = root.__isList(p) ? p[0] : p
        return typeof first === "string" && first.length > 0 ? first : "bottomRight"
    }
    readonly property bool __showPager: __paginated && displayRows.length > 0 && __pagerPosition !== "none"
                                        && !(pagination.hideOnSinglePage && displayRows.length <= pageSize)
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
    // How many rows of the current page are selected (the header checkbox).
    readonly property int __selectedCount: {
        let n = 0
        for (const entry of root.pageRows)
            if (root.selectedRows.indexOf(entry.index) >= 0)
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
    // Selects or clears the rows of the current page (antd's header checkbox).
    function selectAll(selected: bool) {
        const shown = root.pageRows.map(entry => entry.index)
        const next = root.selectedRows.filter(i => shown.indexOf(i) < 0)
        if (selected)
            next.push(...shown)
        next.sort((a, b) => a - b)
        root.selectedRows = next
    }
    function cellText(column: var, row: var, index: int): string {
        const value = row ? row[root.__keyOf(column)] : undefined
        if (typeof column.render === "function")
            return String(column.render(value, row, index))
        return value === undefined || value === null ? "" : String(value)
    }
    // Sorts by the column with this key ("" order clears sorting).
    function sort(key: string, order: string) {
        root.sortKey = order.length > 0 ? key : ""
        root.sortOrder = order
    }

    function __alignment(column: var): int {
        return column.align === "right" ? Text.AlignRight
             : column.align === "center" ? Text.AlignHCenter : Text.AlignLeft
    }
    function __keyOf(column: var): string {
        if (!column)
            return ""
        const key = column.key ?? column.dataIndex
        return key === undefined || key === null ? "" : String(key)
    }
    function __columnOf(key: string): var {
        if (key.length === 0)
            return null
        for (const c of root.columns || [])
            if (root.__keyOf(c) === key)
                return c
        return null
    }
    function __sortable(column: var): bool {
        const s = column ? column.sorter : undefined
        return s === true || typeof s === "function" || (!!s && typeof s.compare === "function")
    }
    function __compare(column: var, a: var, b: var): real {
        const s = column.sorter
        if (typeof s === "function")
            return Number(s(a, b)) || 0
        if (s && typeof s.compare === "function")
            return Number(s.compare(a, b)) || 0
        const key = root.__keyOf(column)
        const va = a ? a[key] : undefined
        const vb = b ? b[key] : undefined
        const emptyA = va === undefined || va === null || va === ""
        const emptyB = vb === undefined || vb === null || vb === ""
        if (emptyA || emptyB)
            return emptyA === emptyB ? 0 : emptyA ? -1 : 1
        if (typeof va === "number" && typeof vb === "number")
            return va - vb
        return String(va).localeCompare(String(vb))
    }
    // Arrays from a Repeater's modelData can be sequence wrappers rather than
    // JS arrays (Array.isArray is false for them).
    function __isList(value: var): bool {
        return value !== undefined && value !== null && typeof value !== "string"
               && typeof value.length === "number"
    }
    function __directions(column: var): var {
        const d = column && root.__isList(column.sortDirections) ? Array.from(column.sortDirections) : root.sortDirections
        return d && d.length > 0 ? d : ["ascend", "descend"]
    }
    function __orderOf(column: var): string {
        return root.__keyOf(column) === root.sortKey ? root.sortOrder : ""
    }
    // antd's nextSortDirection: the next direction, then back to unsorted.
    function __nextOrder(column: var): string {
        const directions = root.__directions(column)
        const current = root.__orderOf(column)
        if (current.length === 0)
            return directions[0]
        const i = directions.indexOf(current)
        return i >= 0 && i + 1 < directions.length ? directions[i + 1] : ""
    }
    function __toggleSort(column: var) {
        const key = root.__keyOf(column)
        const order = root.__nextOrder(column)
        root.sort(key, order)
        root.sortChanged(key, order)
    }
    // Applies a column's filter values (and goes back to the first page).
    function filter(key: string, values: var) {
        const next = Object.assign({}, root.filteredValues)
        if (root.__isList(values) && values.length > 0)
            next[key] = Array.from(values)
        else
            delete next[key]
        root.filteredValues = next
        root.currentPage = 1
    }
    function __applyFilter(column: var, values: var) {
        const key = root.__keyOf(column)
        root.filter(key, values)
        root.filterChanged(key, values)
    }
    // The initial filters from the columns' filteredValue (wins) or defaultFilteredValue.
    function __initFilters() {
        let next = null
        for (const c of root.columns || []) {
            const key = root.__keyOf(c)
            const values = root.__isList(c.filteredValue) ? c.filteredValue
                         : root.filteredValues[key] === undefined && root.__isList(c.defaultFilteredValue)
                           ? c.defaultFilteredValue : null
            if (values === null)
                continue
            next = next ?? Object.assign({}, root.filteredValues)
            if (values.length > 0)
                next[key] = Array.from(values)
            else
                delete next[key]
        }
        if (next)
            root.filteredValues = next
    }

    // The initial sort from the columns' sortOrder (wins) or defaultSortOrder.
    function __initSort() {
        let fallback = null
        for (const c of root.columns || []) {
            if (!root.__sortable(c))
                continue
            if (c.sortOrder !== undefined) {
                root.sort(root.__keyOf(c), c.sortOrder ? String(c.sortOrder) : "")
                return
            }
            if (!fallback && c.defaultSortOrder)
                fallback = c
        }
        if (fallback && root.sortKey.length === 0)
            root.sort(root.__keyOf(fallback), String(fallback.defaultSortOrder))
    }

    function __initPagination() {
        if (!root.__paginated)
            return
        if (root.pagination.pageSize > 0)
            root.pageSize = root.pagination.pageSize
        if (root.pagination.current > 0)
            root.currentPage = root.pagination.current
    }

    onColumnsChanged: {
        __initSort()
        __initFilters()
    }
    onPaginationChanged: __initPagination()
    Component.onCompleted: {
        __initSort()
        __initFilters()
        __initPagination()
    }

    // The built-in pager: margin 16 0, aligned by its position.
    Component {
        id: pagerComponent
        Item {
            implicitHeight: pager.implicitHeight + 2 * root.__t.margin

            Pagination {
                id: pager
                y: root.__t.margin
                width: parent.width
                Ant.size: {
                    const s = root.pagination.size
                    if (s === "large")
                        return Ant.Large
                    if (s === "small")
                        return Ant.Small
                    if (s === "default" || s === "middle")
                        return Ant.Middle
                    return root.size === "large" ? Ant.Middle : Ant.Small
                }
                align: root.__pagerPosition.endsWith("Left") ? "start"
                     : root.__pagerPosition.endsWith("Center") ? "center" : "end"
                total: root.displayRows.length
                current: root.__page
                pageSize: root.pageSize
                simple: !!root.pagination.simple
                showLessItems: !!root.pagination.showLessItems
                showQuickJumper: !!root.pagination.showQuickJumper
                showSizeChanger: root.pagination.showSizeChanger ?? pager.total > pager.totalBoundaryShowSizeChanger
                pageSizeOptions: root.pagination.pageSizeOptions ?? [10, 20, 50, 100]
                showTotal: root.pagination.showTotal ?? null
                onChanged: (page, size) => {
                    root.pageSize = size
                    root.currentPage = page
                    root.pageChanged(page, size)
                }
            }
        }
    }

    ColumnLayout {
        id: layout
        anchors.fill: parent
        spacing: 0

        Loader {
            Layout.fillWidth: true
            active: root.__showPager && root.__pagerPosition.startsWith("top")
            visible: active
            sourceComponent: pagerComponent
        }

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

            // Selection header: select all / none of the shown rows.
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
                    enabled: root.pageRows.length > 0
                    checkState: root.__selectedCount === 0 ? Qt.Unchecked
                              : root.__selectedCount === root.pageRows.length ? Qt.Checked : Qt.PartiallyChecked
                    onClicked: root.selectAll(root.__selectedCount < root.pageRows.length)
                }
            }

            Repeater {
                model: root.columns
                delegate: DataHeaderCell {
                    id: headerCell
                    required property var modelData
                    required property int index
                    objectName: "header:" + root.__keyOf(modelData)
                    width: root.__widths[index] ?? 0
                    token: root.__t
                    column: modelData
                    cellIndex: index + (root.rowSelection ? 1 : 0)
                    cellCount: root.__cellCount
                    bordered: root.bordered
                    rounded: root.title.length === 0
                    padH: root.__padH
                    rowHeight: root.__rowHeight
                    sortOrder: root.__orderOf(modelData)
                    nextSortOrder: root.__nextOrder(modelData)
                    sortDirections: root.__directions(modelData)
                    showSorterTooltip: root.showSorterTooltip
                    filteredValues: root.filteredValues[root.__keyOf(modelData)] ?? []
                    onFilterConfirmed: values => root.__applyFilter(headerCell.modelData, values)
                    onClicked: {
                        if (headerCell.sortable)
                            root.__toggleSort(headerCell.modelData)
                    }
                }
            }
        }

        // ---- Body.
        ListView {
            id: body
            visible: root.displayRows.length > 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: contentHeight
            clip: true
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            model: root.pageRows

            delegate: Item {
                id: rowItem
                required property var modelData
                // The index into `rows`.
                readonly property int sourceIndex: modelData.index
                readonly property var row: modelData.row
                width: ListView.view.width
                height: root.__rowHeight

                readonly property bool __selected: root.isSelected(sourceIndex)
                readonly property bool __hovered: root.__hoveredRow === sourceIndex

                HoverHandler {
                    onHoveredChanged: {
                        if (hovered)
                            root.__hoveredRow = rowItem.sourceIndex
                        else if (root.__hoveredRow === rowItem.sourceIndex)
                            root.__hoveredRow = -1
                    }
                }
                TapHandler {
                    onTapped: root.rowClicked(rowItem.sourceIndex, rowItem.row)
                }

                Row {
                    Item {
                        visible: root.rowSelection
                        width: root.__selectionWidth
                        height: root.__rowHeight
                        DataCell {
                            anchors.fill: parent
                            token: root.__t
                            row: rowItem.sourceIndex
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
                            onClicked: root.setSelected(rowItem.sourceIndex, !rowItem.__selected)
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
                                row: rowItem.sourceIndex
                                column: cell.index + (root.rowSelection ? 1 : 0)
                                columns: root.__cellCount
                                bordered: root.bordered
                                hovered: rowItem.__hovered
                                selected: rowItem.__selected
                                sortActive: root.sortOrder.length > 0
                                            && root.__keyOf(cell.modelData) === root.sortKey
                            }
                            Text {
                                anchors.fill: parent
                                anchors.leftMargin: root.__padH
                                anchors.rightMargin: root.__padH
                                anchors.bottomMargin: root.__t.lineWidth
                                verticalAlignment: Text.AlignVCenter
                                horizontalAlignment: root.__alignment(cell.modelData)
                                text: root.cellText(cell.modelData, rowItem.row, rowItem.sourceIndex)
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
            visible: root.displayRows.length === 0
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

        Loader {
            Layout.fillWidth: true
            active: root.__showPager && !root.__pagerPosition.startsWith("top")
            visible: active
            sourceComponent: pagerComponent
        }
    }
}
