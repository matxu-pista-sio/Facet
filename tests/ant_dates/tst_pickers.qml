// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// DatePicker, RangePicker, TimePicker and CalendarView: formats, typed
// input, keyboard picking, panel modes, disabled dates, ranges and time
// steps. Run in America/New_York, so DST changes are crossed.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Ant

Item {
    id: root
    width: 1000
    height: 800

    readonly property var us: Qt.locale("en_US")
    readonly property var de: Qt.locale("de_DE")

    function day(y, m, d) {
        return new Date(y, m, d)
    }

    Component {
        id: datePickerComponent
        DatePicker { locale: root.us }
    }
    Component {
        id: rangePickerComponent
        RangePicker { locale: root.us }
    }
    Component {
        id: timePickerComponent
        TimePicker { locale: root.us }
    }
    Component {
        id: calendarComponent
        CalendarView { locale: root.us }
    }
    Component {
        id: spyComponent
        SignalSpy { }
    }

    TestCase {
        name: "DatePicker"
        when: windowShown

        function make(props) {
            const p = createTemporaryObject(datePickerComponent, root, props || {})
            verify(p)
            return p
        }
        function typeText(item, text) {
            item.forceActiveFocus()
            item.selectAll()
            for (const ch of text)
                keyClick(ch)
        }

        function test_formats_data() {
            return [
                { tag: "date", picker: "date", value: root.day(2026, 11, 10), text: "2026-12-10" },
                { tag: "week", picker: "week", value: root.day(2026, 11, 10), text: "2026-50th" },
                { tag: "week, Jan 1st", picker: "week", value: root.day(2027, 0, 1), text: "2027-1st" },
                { tag: "month", picker: "month", value: root.day(2026, 11, 10), text: "2026-12" },
                { tag: "quarter", picker: "quarter", value: root.day(2026, 11, 10), text: "2026-Q4" },
                { tag: "year", picker: "year", value: root.day(2026, 11, 10), text: "2026" }
            ]
        }
        function test_formats(data) {
            const p = make({ picker: data.picker, value: data.value })
            compare(p.text, data.text)
        }

        function test_isoWeeks() {
            // A Monday locale counts ISO 8601 weeks: 2026 has 53 of them.
            const p = make({ picker: "week", locale: root.de, value: root.day(2027, 0, 1) })
            compare(p.text, "2026-53")
            p.value = root.day(2026, 11, 10)
            compare(p.text, "2026-50")
        }

        function test_showTime() {
            const p = make({ showTime: true, value: new Date(2026, 11, 10, 9, 41, 5) })
            compare(p.text, "2026-12-10 09:41:05")
            compare(p.needConfirm, true)
        }

        function test_typing() {
            const p = make({ value: root.day(2026, 11, 10) })
            const spy = createTemporaryObject(spyComponent, root, { target: p, signalName: "changed" })
            typeText(p, "2028-02-29")
            keyClick(Qt.Key_Return)
            compare(p.value.getTime(), root.day(2028, 1, 29).getTime())
            compare(spy.count, 1)
            compare(spy.signalArguments[0][1], "2028-02-29")
            // Not a date: the text goes back to the value.
            typeText(p, "2027-02-29")
            keyClick(Qt.Key_Return)
            compare(p.text, "2028-02-29")
            compare(spy.count, 1)
        }

        function test_keyboard() {
            const p = make({ value: root.day(2026, 11, 10) })
            const spy = createTemporaryObject(spyComponent, root, { target: p, signalName: "changed" })
            p.forceActiveFocus()
            keyClick(Qt.Key_Down)
            tryCompare(p, "open", true)
            keyClick(Qt.Key_Right)          // Dec 11
            keyClick(Qt.Key_Down)           // Dec 18
            keyClick(Qt.Key_Return)
            compare(p.value.getTime(), root.day(2026, 11, 18).getTime())
            compare(spy.count, 1)
            compare(spy.signalArguments[0][1], "2026-12-18")
            tryCompare(p, "open", false)
        }

        function test_monthEnds() {
            // A month from Jan 31st is Feb 29th in a leap year; a year after, Feb 28th.
            const p = make({ value: root.day(2028, 0, 31) })
            p.forceActiveFocus()
            keyClick(Qt.Key_Down)
            tryCompare(p, "open", true)
            keyClick(Qt.Key_PageDown)
            keyClick(Qt.Key_PageDown, Qt.ShiftModifier)
            keyClick(Qt.Key_Return)
            compare(p.text, "2029-02-28")
        }

        function test_daylightSaving() {
            // Mar 14th 2027 starts DST in New York; days stay at midnight.
            const p = make({ value: root.day(2027, 2, 13) })
            p.forceActiveFocus()
            keyClick(Qt.Key_Down)
            tryCompare(p, "open", true)
            keyClick(Qt.Key_Right)
            keyClick(Qt.Key_Return)
            compare(p.text, "2027-03-14")
            compare(p.value.getHours(), 0)
            // Nov 7th 2027 ends it.
            p.value = root.day(2027, 10, 6)
            p.open = true
            keyClick(Qt.Key_Right)
            keyClick(Qt.Key_Right)
            keyClick(Qt.Key_Return)
            compare(p.text, "2027-11-08")
            compare(p.value.getHours(), 0)
        }

        function test_panelModes() {
            const p = make({ value: root.day(2026, 11, 10) })
            p.open = true
            const panel = findChild(p, "panel")
            verify(panel)
            compare(panel.mode, "date")
            // Header month button -> month panel -> pick May: back to May's days.
            panel.setMode("month")
            panel.pickCell(root.day(2026, 4, 1))
            compare(panel.mode, "date")
            compare(panel.viewDate.getMonth(), 4)
            // Year -> month, decade -> year.
            panel.setMode("year")
            panel.pickCell(root.day(2030, 0, 1))
            compare(panel.mode, "month")
            compare(panel.viewDate.getFullYear(), 2030)
            panel.setMode("decade")
            panel.pickCell(root.day(2040, 0, 1))
            compare(panel.mode, "year")
            compare(panel.viewDate.getFullYear(), 2040)
            panel.shift(-1, true)
            compare(panel.viewDate.getFullYear(), 2030)
            // Nothing was picked on the way.
            compare(p.value.getTime(), root.day(2026, 11, 10).getTime())
        }

        function test_monthPicker() {
            const p = make({ picker: "month", value: root.day(2026, 11, 10) })
            p.forceActiveFocus()
            keyClick(Qt.Key_Down)
            tryCompare(p, "open", true)
            keyClick(Qt.Key_Up)             // three months back: September
            keyClick(Qt.Key_Return)
            compare(p.text, "2026-09")
        }

        function test_disabledDate() {
            const p = make({ value: root.day(2026, 11, 12), disabledDate: d => d.getDay() === 0,
                             minDate: root.day(2026, 11, 5) })
            p.forceActiveFocus()
            keyClick(Qt.Key_Down)
            tryCompare(p, "open", true)
            keyClick(Qt.Key_Right)          // Sunday the 13th
            keyClick(Qt.Key_Return)
            compare(p.text, "2026-12-12")
            verify(p.open)
            keyClick(Qt.Key_Escape)
            tryCompare(p, "open", false)
            // Typed dates are checked too: a Sunday, and before minDate.
            typeText(p, "2026-12-20")
            keyClick(Qt.Key_Return)
            compare(p.text, "2026-12-12")
            typeText(p, "2026-12-01")
            keyClick(Qt.Key_Return)
            compare(p.text, "2026-12-12")
        }

        function test_mouse() {
            const p = make({ value: root.day(2026, 11, 10) })
            mouseClick(p)
            tryCompare(p, "open", true)
            const panel = findChild(p, "panel")
            waitForRendering(panel)
            // Header 41, body padding 8 18, weekday row and rows 36, columns 36:
            // Dec 2026 starts on Nov 29th, so row 2, column 3 is Dec 16th.
            const x = 18 + 3 * 36 + 18, y = 41 + 8 + 36 + 2 * 36 + 18
            mouseMove(panel, x, y)
            tryVerify(() => p.__preview !== null && p.__preview.getDate() === 16)
            mouseClick(panel, x, y)
            compare(p.text, "2026-12-16")
            tryCompare(p, "open", false)
        }

        function test_clear() {
            const p = make({ value: root.day(2026, 11, 10) })
            const spy = createTemporaryObject(spyComponent, root, { target: p, signalName: "changed" })
            p.clearValue()
            compare(p.value, null)
            compare(p.text, "")
            compare(spy.count, 1)
        }

        function test_confirm() {
            const p = make({ showTime: true, value: new Date(2026, 11, 10, 9, 0, 0) })
            p.open = true
            const panel = findChild(p, "panel")
            panel.pickCell(root.day(2026, 11, 20))
            // Waits for OK; closing drops it.
            compare(p.value.getDate(), 10)
            compare(p.text, "2026-12-20 09:00:00")
            p.open = false
            tryCompare(p, "text", "2026-12-10 09:00:00")
            p.open = true
            panel.pickCell(root.day(2026, 11, 20))
            p.forceActiveFocus()
            keyClick(Qt.Key_Return)
            compare(p.text, "2026-12-20 09:00:00")
            compare(p.value.getDate(), 20)
            compare(p.value.getHours(), 9)
        }
    }

    TestCase {
        name: "RangePicker"
        when: windowShown

        function test_pickRange() {
            const r = createTemporaryObject(rangePickerComponent, root)
            const spy = createTemporaryObject(spyComponent, root, { target: r, signalName: "changed" })
            r.open = true
            const left = findChild(r, "panelLeft")
            verify(left)
            left.pickCell(root.day(2026, 11, 15))
            compare(r.activeIndex, 1)
            // The end before the start: they are swapped.
            left.pickCell(root.day(2026, 11, 8))
            compare(spy.count, 1)
            compare(spy.signalArguments[0][1], ["2026-12-08", "2026-12-15"])
            compare(r.value[0].getTime(), root.day(2026, 11, 8).getTime())
            compare(r.value[1].getTime(), root.day(2026, 11, 15).getTime())
            tryCompare(r, "open", false)
        }

        function test_preview() {
            const r = createTemporaryObject(rangePickerComponent, root)
            r.open = true
            const left = findChild(r, "panelLeft")
            left.pickCell(root.day(2026, 11, 15))
            // Hovering a day before the start previews the range in order.
            left.__hoverDate = root.day(2026, 11, 10)
            compare(r.__shownOrdered[0].getDate(), 10)
            compare(r.__shownOrdered[1].getDate(), 15)
            compare(left.rangeStart.getDate(), 10)
            compare(left.rangeEnd.getDate(), 15)
        }

        function test_panelsMove() {
            const r = createTemporaryObject(rangePickerComponent, root,
                                            { value: [root.day(2026, 11, 8), root.day(2026, 11, 15)] })
            r.open = true
            const left = findChild(r, "panelLeft")
            const right = findChild(r, "panelRight")
            compare(left.viewDate.getMonth(), 11)
            compare(right.viewDate.getMonth(), 0)
            compare(right.viewDate.getFullYear(), 2027)
            right.shift(1, false)
            compare(left.viewDate.getMonth(), 0)
            compare(right.viewDate.getMonth(), 1)
        }

        function test_monthRange() {
            const r = createTemporaryObject(rangePickerComponent, root, { picker: "month" })
            const spy = createTemporaryObject(spyComponent, root, { target: r, signalName: "changed" })
            r.open = true
            const left = findChild(r, "panelLeft")
            compare(left.mode, "month")
            left.pickCell(root.day(2026, 5, 1))
            left.pickCell(root.day(2026, 1, 1))
            compare(spy.signalArguments[0][1], ["2026-02", "2026-06"])
        }
    }

    TestCase {
        name: "TimePicker"
        when: windowShown

        function test_format() {
            const t = createTemporaryObject(timePickerComponent, root, { value: new Date(2026, 11, 10, 13, 8, 23) })
            compare(t.text, "13:08:23")
            t.use12Hours = true
            compare(t.text, "01:08:23 PM")
            t.format = "HH:mm"
            compare(t.text, "13:08")
        }

        function test_steps() {
            const t = createTemporaryObject(timePickerComponent, root,
                                            { hourStep: 2, minuteStep: 15, value: new Date(2026, 11, 10, 12, 15, 20) })
            const panel = findChild(t, "panel")
            compare(panel.columns, ["hour", "minute", "second"])
            compare(panel.__hourCells.length, 12)
            compare(panel.__minuteCells.map(c => c.value), [0, 15, 30, 45])
            t.forceActiveFocus()
            keyClick(Qt.Key_Down)
            tryCompare(t, "open", true)
            keyClick(Qt.Key_Down)           // hour + 2
            keyClick(Qt.Key_Right)          // minute column
            keyClick(Qt.Key_Down)           // minute + 15
            keyClick(Qt.Key_Return)
            compare(t.text, "14:30:20")
            tryCompare(t, "open", false)
        }

        function test_needConfirm() {
            const t = createTemporaryObject(timePickerComponent, root, { value: new Date(2026, 11, 10, 12, 0, 0) })
            t.forceActiveFocus()
            keyClick(Qt.Key_Down)
            tryCompare(t, "open", true)
            keyClick(Qt.Key_Down)
            compare(t.text, "13:00:00")
            keyClick(Qt.Key_Escape)
            tryCompare(t, "open", false)
            compare(t.text, "12:00:00")
            compare(t.value.getHours(), 12)
        }

        function test_typing() {
            const t = createTemporaryObject(timePickerComponent, root,
                                            { use12Hours: true, value: new Date(2026, 11, 10, 12, 0, 0) })
            t.forceActiveFocus()
            t.selectAll()
            for (const ch of "07:30:00 PM")
                keyClick(ch)
            keyClick(Qt.Key_Return)
            compare(t.value.getHours(), 19)
            compare(t.value.getMinutes(), 30)
            // The day is kept.
            compare(t.value.getDate(), 10)
        }

        function test_disabledHours() {
            const t = createTemporaryObject(timePickerComponent, root,
                                            { disabledHours: () => [0, 1, 2], value: new Date(2026, 11, 10, 12, 0, 0) })
            const panel = findChild(t, "panel")
            verify(panel.__hourCells[1].disabled)
            verify(!panel.__hourCells[3].disabled)
        }
    }

    TestCase {
        name: "CalendarView"
        when: windowShown

        function test_fullscreenClick() {
            const c = createTemporaryObject(calendarComponent, root, { width: 700, value: root.day(2026, 11, 15) })
            const spy = createTemporaryObject(spyComponent, root, { target: c, signalName: "selected" })
            const panelSpy = createTemporaryObject(spyComponent, root, { target: c, signalName: "panelChanged" })
            waitForRendering(c)
            // Header 56, body padding 8, weekday row 22, then 116px rows of 100px columns.
            mouseClick(c, 3 * 100 + 50, 56 + 8 + 22 + 2 * 116 + 58)
            compare(spy.count, 1)
            compare(c.value.getTime(), root.day(2026, 11, 16).getTime())
            compare(panelSpy.count, 0)
            // A day of the previous month moves the calendar there.
            mouseClick(c, 50, 56 + 8 + 22 + 58)
            compare(c.value.getTime(), root.day(2026, 10, 29).getTime())
            compare(c.viewDate.getMonth(), 10)
            compare(panelSpy.count, 1)
        }

        function test_cardClick() {
            const c = createTemporaryObject(calendarComponent, root,
                                            { width: 300, fullscreen: false, value: root.day(2026, 11, 15) })
            waitForRendering(c)
            // Header 48, line 1, padding 8, weekday row 18, rows of (256 - 18) / 6.
            mouseClick(c, 3 * 300 / 7 + 20, 48 + 1 + 8 + 18 + 2 * (256 - 18) / 6 + 20)
            compare(c.value.getTime(), root.day(2026, 11, 16).getTime())
        }

        function test_yearMode() {
            const c = createTemporaryObject(calendarComponent, root,
                                            { width: 600, mode: "year", value: root.day(2026, 11, 31) })
            waitForRendering(c)
            // Months in 3 columns of 200px: February keeps the day, clamped.
            mouseClick(c, 200 + 100, 56 + 8 + 58)
            compare(c.value.getTime(), root.day(2026, 1, 28).getTime())
        }

        function test_validRange() {
            const c = createTemporaryObject(calendarComponent, root,
                                            { width: 700, value: root.day(2026, 11, 15),
                                              validRange: [root.day(2026, 11, 10), root.day(2026, 11, 20)] })
            waitForRendering(c)
            mouseClick(c, 3 * 100 + 50, 56 + 8 + 22 + 58)        // Dec 2nd: outside
            compare(c.value.getDate(), 15)
        }
    }
}
