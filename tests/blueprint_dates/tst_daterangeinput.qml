// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// DateRangeInput: the two fields, picking a range in the popover (start,
// then end, then close), typed dates and overlapping ranges.
import QtQuick
import QtTest
import Facet.Blueprint

Item {
    id: root
    width: 900
    height: 700

    Component {
        id: inputComponent
        DateRangeInput {
            x: 20
            y: 20
            locale: Qt.locale("en_US")
            minDate: new Date(2026, 0, 1)
            maxDate: new Date(2027, 5, 30)
            shortcuts: false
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
        name: "DateRangeInput"
        when: windowShown

        function key(d) {
            return d === null ? "null" : d.getFullYear() + "-" + (d.getMonth() + 1) + "-" + d.getDate()
        }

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

        function test_texts() {
            let input = createInput({ value: [new Date(2026, 11, 8), new Date(2026, 11, 17)] })
            compare(input.startInput.text, "2026-12-08")
            compare(input.endInput.text, "2026-12-17")
            input = createInput({})
            compare(input.startInput.text, "")
            compare(input.startInput.placeholderText, "Start date")
            compare(input.endInput.placeholderText, "End date")
        }

        function test_pickInPopover() {
            const input = createInput({})
            input.startInput.forceActiveFocus()
            tryCompare(input.popup, "opened", true)
            compare(input.picker.boundaryToModify, "start")
            mouseClick(findChild(input.picker, "day:" + input.picker.leftYear + "-" + (input.picker.leftMonth + 1) + "-8"))
            // The start is set and the end field takes over.
            verify(input.value[0] !== null)
            verify(input.endInput.activeFocus)
            compare(input.picker.boundaryToModify, "end")
            mouseClick(findChild(input.picker, "day:" + input.picker.leftYear + "-" + (input.picker.leftMonth + 1) + "-17"))
            compare(input.value[1].getDate(), 17)
            tryCompare(input.popup, "visible", false)
            compare(changedSpy.count, 2)
        }

        function test_typing() {
            const input = createInput({ value: [new Date(2026, 11, 8), null] })
            input.endInput.forceActiveFocus()
            type("2026-12-24")
            compare(key(input.value[1]), "2026-12-24")
            compare(changedSpy.count, 1)
            // An end before the start is rejected when leaving the field.
            input.endInput.selectAll()
            type("2026-12-01")
            other.forceActiveFocus()
            compare(input.endInput.text, "Overlapping dates")
            compare(input.endInput.Blueprint.intent, Blueprint.Danger)
            compare(errorSpy.count, 1)
        }

        function test_hoverPreview() {
            const input = createInput({ value: [new Date(2026, 11, 8), null] })
            input.endInput.forceActiveFocus()
            tryCompare(input.popup, "opened", true)
            const cell = findChild(input.picker, "day:2026-12-12")
            verify(cell)
            mouseMove(cell, 10, 10)
            tryCompare(input.endInput, "text", "2026-12-12")
            // Leaving the day restores the range.
            mouseMove(input.picker, 2, 2)
            tryCompare(input.endInput, "text", "")
        }
    }
}
