// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// DateRangePicker: picking ranges with clicks, the hover preview, shortcuts,
// contiguous months and the time pickers.
import QtQuick
import QtTest
import Facet.Blueprint

Item {
    id: root
    width: 900
    height: 600

    Component {
        id: rangeComponent
        DateRangePicker {
            locale: Qt.locale("en_US")
            minDate: new Date(2026, 0, 1)
            maxDate: new Date(2027, 5, 30)
            initialMonth: new Date(2026, 11, 1)
            shortcuts: false
        }
    }

    SignalSpy { id: changedSpy; signalName: "changed" }
    SignalSpy { id: hoverSpy; signalName: "hoverChanged" }

    TestCase {
        name: "DateRangePicker"
        when: windowShown

        function key(d) {
            return d === null ? "null" : d.getFullYear() + "-" + (d.getMonth() + 1) + "-" + d.getDate()
        }

        function createPicker(props) {
            const picker = createTemporaryObject(rangeComponent, root, props)
            verify(picker)
            waitForRendering(picker)
            changedSpy.target = picker
            changedSpy.clear()
            hoverSpy.target = picker
            hoverSpy.clear()
            return picker
        }

        function test_months() {
            const picker = createPicker({})
            compare(picker.leftMonth, 11)
            compare(picker.rightMonth, 0)
            compare(picker.rightYear, 2027)
            // Contiguous: the right month moves with the left one.
            picker.__showLeft(picker.__left() + 1)
            compare(picker.leftMonth, 0)
            compare(picker.rightMonth, 1)
            // The right month never goes past maxDate.
            picker.__showLeft(2027 * 12 + 9)
            compare(picker.leftMonth, 4)
            compare(picker.rightMonth, 5)
        }

        function test_clickRange() {
            const picker = createPicker({})
            mouseClick(findChild(picker, "day:2026-12-17"))
            compare(key(picker.value[0]), "2026-12-17")
            compare(picker.value[1], null)
            // The second click (earlier day) completes the range in order.
            mouseClick(findChild(picker, "day:2026-12-8"))
            compare(key(picker.value[0]), "2026-12-8")
            compare(key(picker.value[1]), "2026-12-17")
            compare(changedSpy.count, 2)
            // A day in the right month starts a new range.
            mouseClick(findChild(picker, "day:2027-1-5"))
            compare(key(picker.value[0]), "2027-1-5")
            compare(picker.value[1], null)
        }

        function test_singleDay() {
            let picker = createPicker({})
            const cell = findChild(picker, "day:2026-12-8")
            mouseClick(cell)
            mouseClick(cell)
            compare(picker.value[0], null)
            compare(picker.value[1], null)
            picker = createPicker({ allowSingleDayRange: true })
            mouseClick(findChild(picker, "day:2026-12-8"))
            mouseClick(findChild(picker, "day:2026-12-8"))
            compare(key(picker.value[0]), "2026-12-8")
            compare(key(picker.value[1]), "2026-12-8")
        }

        function test_hover() {
            const picker = createPicker({ value: [new Date(2026, 11, 8), null] })
            const cell = findChild(picker, "day:2026-12-12")
            mouseMove(cell, 10, 10)
            tryVerify(() => hoverSpy.count > 0)
            const range = hoverSpy.signalArguments[hoverSpy.count - 1][0]
            compare(key(range[0]), "2026-12-8")
            compare(key(range[1]), "2026-12-12")
            compare(picker.__hoverValue[1].getDate(), 12)
        }

        function test_outsideDaysHidden() {
            const picker = createPicker({})
            // November 30th is in December's first week but hidden.
            const cell = findChild(picker, "day:2026-11-30")
            verify(cell)
            verify(!cell.children[0].visible)
        }

        function test_shortcuts() {
            const picker = createPicker({ shortcuts: true, minDate: new Date(new Date().getFullYear() - 3, 0, 1),
                                          maxDate: new Date(new Date().getFullYear() + 1, 0, 1) })
            compare(picker.__shortcutList.length, 6)
            picker.__pickShortcut(0)
            const today = new Date()
            const weekAgo = new Date()
            weekAgo.setDate(weekAgo.getDate() - 6)
            compare(key(picker.value[0]), key(weekAgo))
            compare(key(picker.value[1]), key(today))
            compare(picker.selectedShortcutIndex, 0)
            // Both ends are on display.
            const shown = [picker.__left(), picker.__right()]
            verify(shown.indexOf(picker.__monthOf(picker.value[1])) >= 0)
        }

        function test_independentMonths() {
            const picker = createPicker({ contiguousCalendarMonths: false })
            picker.__showRight(2027 * 12 + 3)
            compare(picker.rightMonth, 3)
            // The left month stays where it was.
            compare(picker.leftMonth, 11)
            compare(picker.leftYear, 2026)
            // ... unless it would pass the right one.
            picker.__showLeft(2027 * 12 + 3)
            compare(picker.rightMonth, 4)
        }

        function test_time() {
            const picker = createPicker({ value: [new Date(2026, 11, 8), new Date(2026, 11, 17)], timePrecision: "minute" })
            picker.__setTime(1, new Date(0, 0, 0, 18, 30))
            compare(picker.value[1].getHours(), 18)
            compare(picker.value[1].getMinutes(), 30)
            compare(key(picker.value[1]), "2026-12-17")
            // The time is kept when the day changes.
            mouseClick(findChild(picker, "day:2026-12-17"))   // clears the end
            mouseClick(findChild(picker, "day:2026-12-20"))
            compare(key(picker.value[1]), "2026-12-20")
            compare(picker.value[1].getHours(), 18)
        }
    }
}
