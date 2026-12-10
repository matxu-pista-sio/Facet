// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// TimePicker: stepping with wrap-around, typed values, min / max and AM / PM.
import QtQuick
import QtTest
import Facet.Blueprint

Item {
    id: root
    width: 400
    height: 300

    Component {
        id: timeComponent
        TimePicker { }
    }

    SignalSpy { id: changedSpy; signalName: "changed" }

    TestCase {
        name: "TimePicker"
        when: windowShown

        function createPicker(props) {
            const picker = createTemporaryObject(timeComponent, root, props)
            verify(picker)
            waitForRendering(picker)
            changedSpy.target = picker
            changedSpy.clear()
            return picker
        }

        function test_defaults() {
            const picker = createPicker({})
            compare(findChild(picker, "hour24").text, "0")
            compare(findChild(picker, "minute").text, "00")
            verify(!findChild(picker, "second"))
            const ms = createPicker({ precision: "millisecond", value: new Date(2026, 0, 1, 9, 5, 7, 42) })
            compare(findChild(ms, "second").text, "07")
            compare(findChild(ms, "ms").text, "042")
        }

        function test_stepWraps() {
            const picker = createPicker({ value: new Date(2026, 0, 1, 23, 59) })
            picker.stepUnit("minute", 1)
            // Only the unit wraps: 23:59 + 1 minute shows 23:00, like Blueprint.
            compare(picker.value.getHours(), 23)
            compare(picker.value.getMinutes(), 0)
            picker.stepUnit("hour24", 1)
            compare(picker.value.getHours(), 0)
            compare(picker.value.getDate(), 1)
            compare(changedSpy.count, 2)
        }

        function test_typing() {
            const picker = createPicker({ value: new Date(2026, 0, 1, 14, 35) })
            const hour = findChild(picker, "hour24")
            hour.forceActiveFocus()
            hour.selectAll()
            keyClick(Qt.Key_9)
            keyClick(Qt.Key_Return)
            compare(picker.value.getHours(), 9)
            compare(hour.text, "9")
            // Out of the unit's range: reverted.
            hour.selectAll()
            keyClick(Qt.Key_3)
            keyClick(Qt.Key_0)
            verify(hour.invalid)
            keyClick(Qt.Key_Return)
            compare(picker.value.getHours(), 9)
            compare(hour.text, "9")
        }

        function test_minMax() {
            const picker = createPicker({ value: new Date(2026, 0, 1, 17, 0),
                                          minTime: new Date(0, 0, 0, 9, 0), maxTime: new Date(0, 0, 0, 17, 30) })
            verify(!picker.setUnit("hour24", 18))
            compare(picker.value.getHours(), 17)
            verify(picker.setUnit("minute", 30))
            verify(!picker.setUnit("minute", 31))
            compare(picker.value.getMinutes(), 30)
            // A value outside the range shows the nearest bound.
            const early = createPicker({ value: new Date(2026, 0, 1, 6, 0), minTime: new Date(0, 0, 0, 9, 0) })
            compare(findChild(early, "hour24").text, "9")
        }

        function test_amPm() {
            const picker = createPicker({ useAmPm: true, value: new Date(2026, 0, 1, 14, 35) })
            const hour = findChild(picker, "hour12")
            compare(hour.text, "2")
            verify(picker.__pm)
            picker.stepUnit("hour12", 1)
            compare(picker.value.getHours(), 15)
            // 12 PM is noon, 12 AM midnight.
            verify(picker.setUnit("hour12", 12))
            compare(picker.value.getHours(), 12)
        }

        function test_disabled() {
            const picker = createPicker({ value: new Date(2026, 0, 1, 14, 35), enabled: false })
            picker.stepUnit("minute", 1)
            compare(picker.value.getMinutes(), 35)
            compare(changedSpy.count, 0)
        }
    }
}
