// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The list of the Select family (Blueprint's Menu as the QueryList renders
// it): one SelectMenuItem per filtered item, plus the "Create" row and the
// "No results." row. Its implicit width fits the widest item (measured over
// all items, so the popover does not jump while filtering) and its implicit
// height stops at maxHeight, after which it scrolls.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Blueprint

ListView {
    id: list

    required property SelectQueryList queryList
    // A custom row Component (Blueprint's itemRenderer). It gets `index`,
    // its row: the item is queryList.filteredItems[index], and it should call
    // queryList.selectRow(index) when clicked. (The model is a row count, not
    // the items: a JS array model would hand delegates copies of the objects.)
    property Component itemDelegate: null
    // function (item) => bool: rows to show with a tick.
    property var isSelected: null
    // Rows leave room for the tick (Blueprint's listoption rows).
    property bool selectable: true
    property string noResultsText: qsTr("No results.")
    // function (query) => string for the "Create" row.
    property var createText: query => qsTr("Create \"%1\"").arg(query)
    property real maxHeight: 300
    property font font
    font.pixelSize: Tokens.fontSize

    readonly property bool showNoResults: queryList.filteredItems.length === 0 && !queryList.createVisible
                                          && noResultsText.length > 0
    // Rows on show, the "No results." row included.
    readonly property int rowCount: queryList.rowCount + (showNoResults ? 1 : 0)
    readonly property real rowWidth: width - leftMargin - rightMargin

    property FontMetrics __metrics: FontMetrics { font: list.font }

    // Widest row of all the items (the first 500), as SelectMenuItem lays it out.
    readonly property real rowsImplicitWidth: {
        // Reading the font makes this re-run once the metrics have the real font.
        if (__metrics.font.pixelSize <= 0)
            return 0
        const q = queryList
        const all = q.items ? q.items : []
        let widest = __metrics.advanceWidth(noResultsText)
        for (let i = 0; i < Math.min(all.length, 500); ++i) {
            let w = __metrics.advanceWidth(q.textOf(all[i]))
            const label = q.labelOf(all[i])
            if (label.length > 0)
                w += 8 + __metrics.advanceWidth(label)
            if (q.iconOf(all[i]).length > 0)
                w += Tokens.iconSize + 8
            widest = Math.max(widest, w)
        }
        return Math.ceil(widest) + (selectable ? 20 : 8) + 8
    }

    function positionActive() {
        if (queryList.createActive)
            queryList.createFirst ? positionViewAtBeginning() : positionViewAtEnd()
        else if (queryList.activeIndex >= 0)
            positionViewAtIndex(queryList.activeIndex, ListView.Contain)
    }

    implicitWidth: rowsImplicitWidth + leftMargin + rightMargin
    implicitHeight: Math.min(maxHeight, contentHeight + topMargin + bottomMargin)
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight + topMargin + bottomMargin > height
    model: queryList.filteredItems.length
    delegate: itemDelegate ? itemDelegate : defaultRow
    ScrollIndicator.vertical: ScrollIndicator { }

    Connections {
        target: list.queryList
        function onActiveIndexChanged() { Qt.callLater(list.positionActive) }
        function onCreateActiveChanged() { Qt.callLater(list.positionActive) }
    }

    Component {
        id: defaultRow
        SelectMenuItem {
            required property int index
            readonly property var item: list.queryList.filteredItems[index]

            width: list.rowWidth
            text: list.queryList.textOf(item)
            label: list.queryList.labelOf(item)
            iconName: list.queryList.iconOf(item)
            active: list.queryList.activeIndex === index
            selected: typeof list.isSelected === "function" && list.isSelected(item)
            selectable: list.selectable
            enabled: !list.queryList.isDisabled(item, list.queryList.filteredIndexes[index])
            onClicked: list.queryList.selectRow(index)
        }
    }

    Component {
        id: createRow
        SelectMenuItem {
            width: list.rowWidth
            iconName: "add"
            text: list.createText(list.queryList.query.trim())
            selectable: list.selectable
            active: list.queryList.createActive
            onClicked: list.queryList.selectCreate()
        }
    }

    header: Loader {
        active: list.queryList.createVisible && list.queryList.createFirst
        sourceComponent: createRow
    }

    footer: Column {
        Loader {
            active: list.queryList.createVisible && !list.queryList.createFirst
            sourceComponent: createRow
        }
        SelectMenuItem {
            visible: list.showNoResults
            width: list.rowWidth
            text: list.noResultsText
            selectable: list.selectable
            enabled: false
        }
    }
}
