// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The filtering, active item and keyboard logic shared by Select, Suggest,
// MultiSelect and Omnibar (Blueprint's QueryList, @blueprintjs/select).
//
// Items are a JS array of strings or objects. The query filters them with
// itemListPredicate(query, items), itemPredicate(query, item, index,
// exactMatch) or, by default, a case-insensitive substring match on the item
// text. The active item is the one Enter picks; it moves with moveActive()
// over enabled items, wrapping around, and through the optional "Create"
// row (createNewItemFromQuery). Keep the results read-only: they are
// recomputed by refresh() whenever the query, the items or a predicate change.
import QtQuick

QtObject {
    id: root

    property var items: []
    property string textRole
    property string labelRole
    property string iconRole
    property string disabledRole: "disabled"
    property var itemPredicate: null
    property var itemListPredicate: null
    property var itemDisabled: null
    // A function (a, b) => bool, or a role name to compare items by.
    property var itemsEqual: null
    property var createNewItemFromQuery: null
    property string createNewItemPosition: "last"
    property bool resetOnQuery: true
    property bool filterable: true

    property string query
    property var activeItem: null
    property bool createActive: false

    // Results of the last refresh().
    property var filteredItems: []
    property var filteredIndexes: []
    property var createdItem: undefined
    property bool createVisible: false

    readonly property int activeIndex: createActive ? -1 : indexIn(filteredItems, activeItem)
    readonly property bool createFirst: createNewItemPosition === "first"
    readonly property int rowCount: filteredItems.length + (createVisible ? 1 : 0)

    // index: the item's index in `items`, -1 for a created item.
    signal itemSelected(var item, int index)

    function textOf(item: var): string {
        if (item === null || item === undefined)
            return ""
        if (typeof item !== "object")
            return String(item)
        if (textRole.length > 0)
            return item[textRole] === undefined || item[textRole] === null ? "" : String(item[textRole])
        for (const key of ["text", "label", "title", "name"]) {
            if (item[key] !== undefined && item[key] !== null)
                return String(item[key])
        }
        return String(item)
    }
    function labelOf(item: var): string {
        if (labelRole.length === 0 || item === null || typeof item !== "object")
            return ""
        const value = item[labelRole]
        return value === undefined || value === null ? "" : String(value)
    }
    function iconOf(item: var): string {
        if (iconRole.length === 0 || item === null || typeof item !== "object")
            return ""
        const value = item[iconRole]
        return value === undefined || value === null ? "" : String(value)
    }
    function isDisabled(item: var, index: int): bool {
        if (typeof itemDisabled === "function")
            return !!itemDisabled(item, index)
        if (disabledRole.length > 0 && item !== null && typeof item === "object")
            return !!item[disabledRole]
        return false
    }
    function equal(a: var, b: var): bool {
        if (typeof itemsEqual === "function")
            return !!itemsEqual(a, b)
        if (typeof itemsEqual === "string" && itemsEqual.length > 0
                && a !== null && b !== null && typeof a === "object" && typeof b === "object")
            return a[itemsEqual] === b[itemsEqual]
        return a === b
    }
    function indexIn(list: var, item: var): int {
        if (item === null || item === undefined || !list)
            return -1
        for (let i = 0; i < list.length; ++i) {
            if (equal(list[i], item))
                return i
        }
        return -1
    }
    function matches(query: string, item: var): bool {
        return textOf(item).toLowerCase().indexOf(query.toLowerCase()) >= 0
    }

    function refresh(resetActive: bool) {
        const q = query.trim()
        const all = items ? items : []
        let list = []
        let indexes = []
        if (filterable && typeof itemListPredicate === "function") {
            list = itemListPredicate(q, all) || []
            indexes = list.map(item => indexIn(all, item))
        } else {
            const predicate = typeof itemPredicate === "function" ? itemPredicate : null
            for (let i = 0; i < all.length; ++i) {
                const keep = !filterable || (predicate ? predicate(q, all[i], i, false) : matches(q, all[i]))
                if (keep) {
                    list.push(all[i])
                    indexes.push(i)
                }
            }
        }
        filteredItems = list
        filteredIndexes = indexes

        // The "Create" row shows unless the new item is already listed.
        let created = undefined
        if (typeof createNewItemFromQuery === "function" && q.length > 0)
            created = createNewItemFromQuery(q)
        createdItem = created
        createVisible = created !== undefined && created !== null && !list.some(item => {
            const news = Array.isArray(created) ? created : [created]
            return news.some(n => equal(item, n) || textOf(item).toLowerCase() === textOf(n).toLowerCase())
        })

        const index = indexIn(list, activeItem)
        const stale = index < 0 || isDisabled(list[index], indexes[index])
        if (createActive && !createVisible)
            createActive = false
        if (resetActive || (stale && !createActive)) {
            if (createVisible && createFirst) {
                createActive = true
            } else {
                createActive = false
                const first = nextEnabled(-1, 1)
                activeItem = first >= 0 ? list[first] : null
            }
        }
    }
    function resetQuery() {
        if (query.length > 0)
            query = ""
        else
            refresh(true)
    }

    // The next enabled row after `start` in `direction`, wrapping; -1 if none.
    function nextEnabled(start: int, direction: int): int {
        const n = filteredItems.length
        if (n === 0)
            return -1
        let index = start
        for (let k = 0; k < n; ++k) {
            index = ((index + direction) % n + n) % n
            if (!isDisabled(filteredItems[index], filteredIndexes[index]))
                return index
        }
        return -1
    }
    function setActiveItem(item: var) {
        createActive = false
        activeItem = item
    }
    function moveActive(direction: int) {
        const n = filteredItems.length
        const start = createActive ? -1 : activeIndex
        // Like Blueprint, stepping off either end of the list reaches "Create".
        if (createVisible && !createActive && ((start === 0 && direction < 0) || (start === n - 1 && direction > 0))) {
            createActive = true
            return
        }
        const next = nextEnabled(start < 0 && direction < 0 ? n : start, direction)
        if (next >= 0)
            setActiveItem(filteredItems[next])
        else if (createVisible)
            createActive = true
    }
    function moveActiveToEdge(last: bool) {
        const next = last ? nextEnabled(filteredItems.length, -1) : nextEnabled(-1, 1)
        if (next >= 0)
            setActiveItem(filteredItems[next])
    }
    // Enter: the active item, or a new item from the query.
    function selectActive(): bool {
        if (createActive || (activeIndex < 0 && createVisible))
            return selectCreate()
        return activeIndex >= 0 ? selectRow(activeIndex) : false
    }
    function selectRow(row: int): bool {
        if (row < 0 || row >= filteredItems.length)
            return false
        const item = filteredItems[row]
        const index = filteredIndexes[row]
        if (isDisabled(item, index))
            return false
        setActiveItem(item)
        itemSelected(item, index)
        return true
    }
    function selectCreate(): bool {
        if (typeof createNewItemFromQuery !== "function")
            return false
        const created = createNewItemFromQuery(query.trim())
        if (created === undefined || created === null)
            return false
        for (const item of Array.isArray(created) ? created : [created])
            itemSelected(item, -1)
        return true
    }
    // Text that matches an item exactly picks that item (pasting into
    // MultiSelect); otherwise it may create one.
    function itemForText(text: string): var {
        const all = items ? items : []
        const predicate = typeof itemPredicate === "function" ? itemPredicate : null
        for (let i = 0; i < all.length; ++i) {
            const exact = predicate ? predicate(text, all[i], i, true)
                                    : textOf(all[i]).toLowerCase() === text.toLowerCase()
            if (exact)
                return { item: all[i], index: i }
        }
        return null
    }

    onQueryChanged: refresh(resetOnQuery)
    onItemsChanged: refresh(false)
    onItemPredicateChanged: refresh(false)
    onItemListPredicateChanged: refresh(false)
    onTextRoleChanged: refresh(false)
    onFilterableChanged: refresh(false)
    onCreateNewItemFromQueryChanged: refresh(false)
    Component.onCompleted: refresh(false)
}
