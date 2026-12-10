// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Select, Suggest, MultiSelect and Omnibar: filtering, the keyboard-active
// row, picking, the Create row, toggling and pasting.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Blueprint

Item {
    id: root
    width: 900
    height: 700

    readonly property var fruits: ["Apple", "Banana", "Cherry", "Date", "Elderberry"]
    readonly property var films: [
        { title: "Alien", year: 1979 },
        { title: "Aliens", year: 1986 },
        { title: "Brazil", year: 1985, disabled: true },
        { title: "Casablanca", year: 1942 }
    ]

    Select {
        id: select
        x: 20
        y: 20
        items: root.fruits
    }
    SignalSpy { id: selectSpy; target: select; signalName: "itemSelected" }

    Select {
        id: filmSelect
        x: 260
        y: 20
        items: root.films
        textRole: "title"
        labelRole: "year"
        createNewItemFromQuery: query => ({ title: query, year: 2026 })
    }
    SignalSpy { id: filmSpy; target: filmSelect; signalName: "itemSelected" }

    // A target that is not a button opens the list on a tap.
    Select {
        id: rectSelect
        x: 560
        y: 20
        items: root.fruits
        target: Rectangle {
            implicitWidth: 80
            implicitHeight: 30
            color: "tomato"
        }
    }

    Suggest {
        id: suggest
        x: 20
        y: 380
        width: 200
        items: root.fruits
    }
    SignalSpy { id: suggestSpy; target: suggest; signalName: "itemSelected" }

    MultiSelect {
        id: multi
        x: 300
        y: 380
        width: 300
        items: root.fruits
    }
    SignalSpy { id: multiAddSpy; target: multi; signalName: "itemSelected" }
    SignalSpy { id: multiRemoveSpy; target: multi; signalName: "itemRemoved" }

    Omnibar {
        id: omnibar
        items: root.fruits
    }
    SignalSpy { id: omnibarSpy; target: omnibar; signalName: "itemSelected" }

    // Puts text on the clipboard for the paste test.
    TextInput {
        id: clipboard
        x: 700
        y: 20
        width: 100
        height: 20
    }

    TestCase {
        name: "SelectFamily"
        when: windowShown

        function typeText(text) {
            for (const ch of text)
                keyClick(ch)
        }

        function cleanup() {
            for (const p of [select.popup, filmSelect.popup, suggest.popup, multi.popup])
                p.close()
            omnibar.close()
            tryCompare(select.popup, "visible", false)
            tryCompare(omnibar, "visible", false)
        }

        function test_select_filterAndPick() {
            selectSpy.clear()
            select.query = ""
            mouseClick(select)
            tryCompare(select.popup, "opened", true)
            compare(select.filteredItems.length, 5)
            compare(select.activeIndex, 0)
            typeText("an")
            compare(select.query, "an")
            compare(select.filteredItems, ["Banana"])
            compare(select.activeIndex, 0)
            keyClick(Qt.Key_Return)
            compare(selectSpy.count, 1)
            compare(selectSpy.signalArguments[0][0], "Banana")
            compare(selectSpy.signalArguments[0][1], 1)
            compare(select.selectedItem, "Banana")
            compare(select.currentIndex, 1)
            compare(select.displayText, "Banana")
            tryCompare(select.popup, "visible", false)
        }

        function test_select_reopensOnTheSelectedItem() {
            select.query = ""
            select.selectedItem = "Date"
            select.open()
            tryCompare(select.popup, "opened", true)
            compare(select.activeIndex, 3)
        }

        function test_select_keyboardWrapsAndSkipsDisabled() {
            filmSelect.query = ""
            filmSelect.selectedItem = null
            filmSelect.open()
            tryCompare(filmSelect.popup, "opened", true)
            filmSelect.activeItem = root.films[0]
            compare(filmSelect.activeIndex, 0)
            keyClick(Qt.Key_Down)
            compare(filmSelect.activeIndex, 1)
            keyClick(Qt.Key_Down)
            compare(filmSelect.activeIndex, 3)       // skips the disabled "Brazil"
            keyClick(Qt.Key_Down)
            compare(filmSelect.activeIndex, 0)       // wraps around
            keyClick(Qt.Key_Up)
            compare(filmSelect.activeIndex, 3)
            keyClick(Qt.Key_Escape)
            tryCompare(filmSelect.popup, "visible", false)
        }

        function test_select_disabledItemCannotBePicked() {
            filmSpy.clear()
            filmSelect.query = ""
            filmSelect.open()
            tryCompare(filmSelect.popup, "opened", true)
            verify(!filmSelect.selectRow(2))
            compare(filmSpy.count, 0)
        }

        function test_select_createsANewItem() {
            filmSpy.clear()
            filmSelect.open()
            tryCompare(filmSelect.popup, "opened", true)
            filmSelect.query = "Metropolis"
            compare(filmSelect.filteredItems.length, 0)
            keyClick(Qt.Key_Return)
            compare(filmSpy.count, 1)
            compare(filmSpy.signalArguments[0][0].title, "Metropolis")
            compare(filmSpy.signalArguments[0][1], -1)
            compare(filmSelect.selectedItem.title, "Metropolis")
        }

        function test_select_noCreateRowForAnExistingItem() {
            filmSelect.open()
            tryCompare(filmSelect.popup, "opened", true)
            // "alien" is listed ("Alien"), so Down wraps instead of reaching Create.
            filmSelect.query = "alien"
            compare(filmSelect.filteredItems.length, 2)
            compare(filmSelect.activeIndex, 0)
            keyClick(Qt.Key_Down)
            compare(filmSelect.activeIndex, 1)
            keyClick(Qt.Key_Down)
            compare(filmSelect.activeIndex, 0)
            // "Alie" is not: Down from the last row reaches the Create row.
            filmSelect.query = "Alie"
            keyClick(Qt.Key_Down)
            keyClick(Qt.Key_Down)
            compare(filmSelect.activeIndex, -1)
        }

        function test_select_noResults() {
            selectSpy.clear()
            select.open()
            tryCompare(select.popup, "opened", true)
            select.query = "zzz"
            compare(select.filteredItems.length, 0)
            compare(select.activeIndex, -1)
            keyClick(Qt.Key_Return)
            compare(selectSpy.count, 0)
            select.query = ""
        }

        function test_select_customPredicate() {
            select.itemPredicate = (query, item) => item.startsWith(query)
            select.query = "B"
            compare(select.filteredItems, ["Banana"])
            select.query = "an"
            compare(select.filteredItems, [])
            select.itemPredicate = null
            select.query = ""
        }

        function test_select_customTarget() {
            compare(rectSelect.width, 80)
            mouseClick(rectSelect)
            tryCompare(rectSelect.popup, "opened", true)
            keyClick(Qt.Key_Escape)
            tryCompare(rectSelect.popup, "visible", false)
        }

        function test_suggest_typeAndPick() {
            suggestSpy.clear()
            mouseClick(suggest)
            tryCompare(suggest.popup, "opened", true)
            typeText("ch")
            compare(suggest.query, "ch")
            compare(suggest.filteredItems, ["Cherry"])
            keyClick(Qt.Key_Return)
            compare(suggestSpy.count, 1)
            compare(suggest.selectedItem, "Cherry")
            compare(suggest.text, "Cherry")
            tryCompare(suggest.popup, "visible", false)
        }

        function test_suggest_escapeRestoresTheSelection() {
            suggest.selectedItem = "Apple"
            suggest.forceActiveFocus()
            tryCompare(suggest.popup, "opened", true)
            typeText("zz")
            keyClick(Qt.Key_Escape)
            tryCompare(suggest.popup, "visible", false)
            compare(suggest.text, "Apple")
        }

        function test_multiSelect_toggles() {
            multi.selectedItems = []
            multiAddSpy.clear()
            multiRemoveSpy.clear()
            multi.forceActiveFocus()
            tryCompare(multi.popup, "opened", true)
            keyClick(Qt.Key_Down)
            compare(multi.activeIndex, 1)
            keyClick(Qt.Key_Return)
            compare(multi.selectedItems, ["Banana"])
            compare(multiAddSpy.count, 1)
            verify(multi.isItemSelected("Banana"))
            // Picking it again removes it.
            keyClick(Qt.Key_Return)
            compare(multi.selectedItems, [])
            compare(multiRemoveSpy.count, 1)
        }

        function test_multiSelect_backspaceRemovesTags() {
            multi.selectedItems = ["Apple", "Cherry"]
            multiRemoveSpy.clear()
            multi.forceActiveFocus()
            keyClick(Qt.Key_Backspace)
            keyClick(Qt.Key_Backspace)
            compare(multi.selectedItems, ["Apple"])
            compare(multiRemoveSpy.count, 1)
            compare(multiRemoveSpy.signalArguments[0][0], "Cherry")
            compare(multiRemoveSpy.signalArguments[0][1], 1)
        }

        function test_multiSelect_pastePicksItems() {
            multi.selectedItems = []
            clipboard.text = "date, apple, Kiwi"
            clipboard.selectAll()
            clipboard.copy()
            multi.forceActiveFocus()
            keySequence(StandardKey.Paste)
            compare(multi.selectedItems, ["Date", "Apple"])
            // Unknown values stay in the field.
            compare(multi.query, "Kiwi")
            multi.query = ""
        }

        function test_multiSelect_clear() {
            multi.selectedItems = ["Apple", "Banana"]
            const spy = createTemporaryObject(signalSpyComponent, root, { target: multi, signalName: "cleared" })
            multi.clear()
            compare(multi.selectedItems, [])
            compare(spy.count, 1)
        }

        function test_omnibar_pickCloses() {
            omnibarSpy.clear()
            omnibar.query = ""
            omnibar.open()
            tryCompare(omnibar, "opened", true)
            verify(omnibar.isOpen)
            typeText("da")
            compare(omnibar.filteredItems, ["Date"])
            keyClick(Qt.Key_Return)
            compare(omnibarSpy.count, 1)
            compare(omnibarSpy.signalArguments[0][0], "Date")
            tryCompare(omnibar, "visible", false)
        }

        function test_omnibar_escapeCloses() {
            omnibar.open()
            tryCompare(omnibar, "opened", true)
            keyClick(Qt.Key_Escape)
            tryCompare(omnibar, "visible", false)
        }
    }

    Component {
        id: signalSpyComponent
        SignalSpy { }
    }
}
