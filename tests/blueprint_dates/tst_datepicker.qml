// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// DatePicker: picking and clearing days, moving between months (the value
// moves along, like Blueprint), min / max, shortcuts, actions and keys.
import QtQuick
import QtTest
import Facet.Blueprint

Item {
    id: root
    width: 800
    height: 600

    Component {
        id: pickerComponent
        DatePicker {
            locale: Qt.locale("en_US")
            minDate: new Date(2026, 0, 1)
            maxDate: new Date(2027, 5, 30, 18, 0)
        }
    }

    SignalSpy { id: changedSpy; signalName: "changed" }

    TestCase {
        name: "DatePicker"
        when: windowShown

        function key(d) {
            return d === null ? "null" : d.getFullYear() + "-" + (d.getMonth() + 1) + "-" + d.getDate()
        }

        function createPicker(props) {
            const picker = createTemporaryObject(pickerComponent, root, props)
            verify(picker)
            waitForRendering(picker)
            changedSpy.target = picker
            changedSpy.clear()
            return picker
        }

        function test_clickDay() {
            const picker = createPicker({ value: new Date(2026, 11, 10, 14, 35) })
            compare(picker.displayYear, 2026)
            compare(picker.displayMonth, 11)
            const cell = findChild(picker, "day:2026-12-15")
            verify(cell)
            mouseClick(cell)
            compare(key(picker.value), "2026-12-15")
            // The time of the old value is kept.
            compare(picker.value.getHours(), 14)
            compare(picker.value.getMinutes(), 35)
            compare(changedSpy.count, 1)
            compare(changedSpy.signalArguments[0][1], true)
            // Clicking the selected day again clears it.
            mouseClick(cell)
            compare(picker.value, null)
            compare(changedSpy.count, 2)
        }

        function test_noClear() {
            const picker = createPicker({ value: new Date(2026, 11, 10), canClearSelection: false })
            mouseClick(findChild(picker, "day:2026-12-10"))
            compare(key(picker.value), "2026-12-10")
        }

        function test_outsideDayShowsItsMonth() {
            const picker = createPicker({ value: new Date(2026, 11, 10) })
            mouseClick(findChild(picker, "day:2027-1-2"))
            compare(key(picker.value), "2027-1-2")
            compare(picker.displayMonth, 0)
            compare(picker.displayYear, 2027)
        }

        function test_monthMovesValue() {
            const picker = createPicker({ value: new Date(2026, 11, 31, 9, 15) })
            picker.showMonth(2027, 1, true)
            // January 31st becomes February 28th, with the time kept.
            compare(key(picker.value), "2027-2-28")
            compare(picker.value.getHours(), 9)
            compare(changedSpy.count, 1)
            compare(changedSpy.signalArguments[0][1], false)
            // Beyond maxDate: clamped to it.
            picker.showMonth(2027, 11, true)
            compare(key(picker.value), "2027-6-30")
            compare(picker.displayMonth, 5)
        }

        function test_monthWithoutValue() {
            const picker = createPicker({ initialMonth: new Date(2026, 4, 1) })
            compare(picker.displayMonth, 4)
            picker.showMonth(2026, 7, true)
            compare(picker.displayMonth, 7)
            compare(picker.value, null)
            compare(changedSpy.count, 0)
        }

        function test_disabledDays() {
            const picker = createPicker({ value: new Date(2026, 0, 10), minDate: new Date(2026, 0, 5) })
            mouseClick(findChild(picker, "day:2026-1-3"))
            compare(key(picker.value), "2026-1-10")
            compare(changedSpy.count, 0)
        }

        function test_actionsBar() {
            const picker = createPicker({ value: new Date(2026, 5, 1), showActionsBar: true,
                                          maxDate: new Date(new Date().getFullYear() + 1, 0, 1) })
            picker.__today()
            compare(key(picker.value), key(new Date()))
            picker.__setValue(null, true)
            compare(picker.value, null)
        }

        function test_shortcuts() {
            const picker = createPicker({ shortcuts: true, maxDate: new Date(new Date().getFullYear() + 1, 0, 1),
                                          minDate: new Date(new Date().getFullYear() - 3, 0, 1) })
            compare(picker.__shortcutList.length, 6)
            picker.__pickShortcut(1)
            const yesterday = new Date()
            yesterday.setDate(yesterday.getDate() - 1)
            compare(key(picker.value), key(yesterday))
            compare(picker.selectedShortcutIndex, 1)
            // Custom shortcuts take { label, date }.
            const custom = createPicker({ shortcuts: [{ label: "Launch", date: new Date(2026, 8, 1) }] })
            custom.__pickShortcut(0)
            compare(key(custom.value), "2026-9-1")
            compare(custom.displayMonth, 8)
        }

        function test_keyboard() {
            const picker = createPicker({ value: new Date(2026, 11, 10) })
            const view = findChild(picker, "monthView")
            verify(view)
            view.focusGrid()
            compare(key(view.focusDate), "2026-12-10")
            keyClick(Qt.Key_Right)
            compare(key(view.focusDate), "2026-12-11")
            keyClick(Qt.Key_Down)
            compare(key(view.focusDate), "2026-12-18")
            keyClick(Qt.Key_End)
            compare(key(view.focusDate), "2026-12-19")
            keyClick(Qt.Key_Return)
            compare(key(picker.value), "2026-12-19")
            // Into the next month: the picker follows.
            keyClick(Qt.Key_PageDown)
            compare(key(view.focusDate), "2027-1-19")
            compare(picker.displayMonth, 0)
            compare(picker.displayYear, 2027)
        }

        function test_caption() {
            const picker = createPicker({ value: new Date(2026, 11, 10) })
            const monthSelect = findChild(picker, "monthSelect")
            const yearSelect = findChild(picker, "yearSelect")
            compare(monthSelect.currentText, "December")
            compare(yearSelect.currentText, "2026")
            // Choosing a month in the menu shows it (and moves the day along).
            monthSelect.activated(monthSelect.model.findIndex(o => o.value === 2))
            compare(picker.displayMonth, 2)
            compare(key(picker.value), "2026-3-10")
            compare(monthSelect.currentText, "March")
            // The menus follow the previous / next buttons.
            mouseClick(findChild(picker, "nextButton"))
            compare(picker.displayMonth, 3)
            compare(monthSelect.currentText, "April")
            yearSelect.activated(yearSelect.model.findIndex(o => o.value === 2027))
            compare(picker.displayYear, 2027)
            compare(yearSelect.currentText, "2027")
            // The previous button hides at minDate's month.
            const atMin = createPicker({ value: new Date(2026, 0, 10) })
            verify(!findChild(atMin, "previousButton").enabled)
            verify(findChild(atMin, "nextButton").enabled)
        }

        function test_time() {
            const picker = createPicker({ value: new Date(2026, 11, 10, 14, 35), timePrecision: "minute" })
            const minute = findChild(picker, "minute")
            verify(minute)
            compare(minute.text, "35")
            minute.forceActiveFocus()
            keyClick(Qt.Key_Up)
            compare(picker.value.getMinutes(), 36)
            compare(key(picker.value), "2026-12-10")
        }
    }
}
