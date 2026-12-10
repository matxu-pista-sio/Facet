// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// AutoComplete: filtering while typing, keyboard choice, backfill, clicks
// and app-driven options.
import QtQuick
import QtTest
import Facet.Ant

Item {
    id: root
    width: 800
    height: 600

    Component {
        id: autoComponent
        AutoComplete {
            x: 20
            y: 20
            width: 240
            options: ["Burns Bay Road", "Downing Street", "Wall Street"]
        }
    }

    SignalSpy { id: selectedSpy; signalName: "selected" }
    SignalSpy { id: changedSpy; signalName: "changed" }
    SignalSpy { id: searchedSpy; signalName: "searched" }

    TestCase {
        name: "AutoComplete"
        when: windowShown

        function createAuto(props) {
            const auto = createTemporaryObject(autoComponent, root, props || {})
            verify(auto)
            for (const spy of [selectedSpy, changedSpy, searchedSpy]) {
                spy.clear()
                spy.target = auto
            }
            auto.forceActiveFocus()
            return auto
        }

        function test_filterAndChoose() {
            const auto = createAuto()
            keyClick(Qt.Key_W)
            keyClick(Qt.Key_A)
            compare(auto.text, "wa")
            compare(searchedSpy.count, 2)
            tryCompare(auto.popup, "visible", true)
            compare(auto.__rows.map(r => r.value), ["Wall Street"])
            compare(auto.__activeRow, 0)
            keyClick(Qt.Key_Return)
            compare(auto.text, "Wall Street")
            compare(selectedSpy.count, 1)
            compare(selectedSpy.signalArguments[0][0], "Wall Street")
            compare(changedSpy.signalArguments[changedSpy.count - 1][0], "Wall Street")
            tryCompare(auto.popup, "visible", false)
        }

        function test_noMatchHidesDropdown() {
            const auto = createAuto()
            keyClick(Qt.Key_Z)
            compare(auto.__rows.length, 0)
            verify(!auto.popup.visible)
            auto.notFoundContent = "Nothing"
            tryCompare(auto.popup, "visible", true)
        }

        function test_backfillAndClick() {
            const auto = createAuto({ backfill: true })
            keyClick(Qt.Key_S)
            compare(auto.__rows.length, 3)       // "s" is in every value
            tryCompare(auto.popup, "opened", true)
            keyClick(Qt.Key_Down)
            compare(auto.__activeRow, 1)
            compare(auto.text, "Downing Street")
            // A click on the third row chooses it.
            mouseClick(auto, 40, auto.height + 4 + 4 + 2 * 32 + 16)
            compare(auto.text, "Wall Street")
            compare(selectedSpy.count, 1)
        }

        function test_appDrivenOptions() {
            const auto = createAuto({ filterOption: false, options: [] })
            auto.searched.connect(text => auto.options = [text, text + text])
            keyClick(Qt.Key_A)
            compare(auto.__rows.map(r => r.value), ["a", "aa"])
            tryCompare(auto.popup, "visible", true)
            keyClick(Qt.Key_Down)
            keyClick(Qt.Key_Return)
            compare(auto.text, "aa")
        }
    }
}
