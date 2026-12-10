// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// DateInput: formatting, typing dates, invalid and out-of-range text, and
// picking a day in the popover.
import QtQuick
import QtTest
import Facet.Blueprint

Item {
    id: root
    width: 800
    height: 600

    Component {
        id: inputComponent
        DateInput {
            x: 20
            y: 20
            locale: Qt.locale("en_US")
            minDate: new Date(2026, 0, 1)
            maxDate: new Date(2027, 5, 30)
        }
    }

    Item {
        id: other
        width: 10
        height: 10
        activeFocusOnTab: true
    }

    SignalSpy { id: changedSpy; signalName: "changed" }
    SignalSpy { id: errorSpy; signalName: "error" }

    TestCase {
        name: "DateInput"
        when: windowShown

        function key(d) {
            return d === null ? "null" : d.getFullYear() + "-" + (d.getMonth() + 1) + "-" + d.getDate()
        }

        // Types `text` one key at a time.
        function type(text) {
            for (const c of text)
                keyClick(c)
        }

        function createInput(props) {
            const input = createTemporaryObject(inputComponent, root, props)
            verify(input)
            waitForRendering(input)
            changedSpy.target = input
            changedSpy.clear()
            errorSpy.target = input
            errorSpy.clear()
            return input
        }

        function test_format() {
            let input = createInput({ value: new Date(2026, 11, 10) })
            compare(input.text, "2026-12-10")
            compare(input.placeholderText, "yyyy-MM-dd")
            input = createInput({ value: new Date(2026, 11, 10, 14, 5), timePrecision: "minute" })
            compare(input.text, "2026-12-10 14:05")
            input = createInput({ value: new Date(2026, 11, 10), format: "dd.MM.yyyy" })
            compare(input.text, "10.12.2026")
            input = createInput({ value: new Date(2026, 11, 10),
                                  formatDate: (d, locale) => "day " + d.getDate(),
                                  parseDate: (s, locale) => new Date(2026, 11, parseInt(s.slice(4), 10)) })
            compare(input.text, "day 10")
            compare(input.placeholderText, "")
        }

        function test_typeValid() {
            const input = createInput({})
            input.forceActiveFocus()
            tryCompare(input.popup, "opened", true)
            type("2026-12-24")
            compare(key(input.value), "2026-12-24")
            compare(changedSpy.count, 1)
            compare(input.Blueprint.intent, Blueprint.NoIntent)
            // The popover's picker follows the typed date.
            compare(key(input.picker.value), "2026-12-24")
            compare(input.picker.displayMonth, 11)
        }

        function test_typeInvalid() {
            const input = createInput({ value: new Date(2026, 11, 10) })
            input.forceActiveFocus()
            input.selectAll()
            type("not a date")
            verify(isNaN(input.value.getTime()))
            compare(input.Blueprint.intent, Blueprint.NoIntent)
            other.forceActiveFocus()
            compare(input.text, "Invalid date")
            compare(input.Blueprint.intent, Blueprint.Danger)
            compare(errorSpy.count, 1)
            compare(input.picker.value, null)
        }

        function test_outOfRange() {
            const input = createInput({ value: new Date(2030, 0, 1) })
            compare(input.text, "Out of range")
            compare(input.Blueprint.intent, Blueprint.Danger)
        }

        function test_clearByEmptying() {
            const input = createInput({ value: new Date(2026, 11, 10) })
            input.forceActiveFocus()
            input.selectAll()
            keyClick(Qt.Key_Backspace)
            compare(changedSpy.count, 1)
            compare(changedSpy.signalArguments[0][0], null)
            other.forceActiveFocus()
            compare(input.value, null)
            compare(input.text, "")
        }

        function test_enterApplies() {
            const input = createInput({ value: new Date(2026, 11, 10) })
            input.forceActiveFocus()
            tryCompare(input.popup, "opened", true)
            input.selectAll()
            type("2026-11-03")
            keyClick(Qt.Key_Return)
            compare(key(input.value), "2026-11-3")
            tryCompare(input.popup, "visible", false)
            verify(input.activeFocus)
        }

        function test_pickDay() {
            const input = createInput({ value: new Date(2026, 11, 10) })
            input.forceActiveFocus()
            tryCompare(input.popup, "opened", true)
            const cell = findChild(input.picker, "day:2026-12-15")
            verify(cell)
            mouseClick(cell)
            compare(key(input.value), "2026-12-15")
            compare(input.text, "2026-12-15")
            // closeOnSelection
            tryCompare(input.popup, "visible", false)
        }

        function test_escape() {
            const input = createInput({ value: new Date(2026, 11, 10) })
            input.forceActiveFocus()
            tryCompare(input.popup, "opened", true)
            keyClick(Qt.Key_Escape)
            tryCompare(input.popup, "visible", false)
            verify(!input.activeFocus)
        }
    }
}
