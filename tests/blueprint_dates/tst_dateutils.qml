// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The date math behind the Blueprint date components (DateUtils.js).
import QtQuick
import QtTest
import "qrc:/qt/qml/Facet/Blueprint/DateUtils.js" as DateUtils

TestCase {
    name: "DateUtils"

    function key(d) {
        return d === null ? "null" : d.getFullYear() + "-" + (d.getMonth() + 1) + "-" + d.getDate()
    }

    function test_monthWeeks() {
        // December 2026 starts on a Tuesday: 5 weeks from Nov 29 (Sunday start).
        let weeks = DateUtils.monthWeeks(2026, 11, 0)
        compare(weeks.length, 5)
        compare(key(weeks[0][0].date), "2026-11-29")
        verify(weeks[0][0].outside)
        verify(!weeks[0][2].outside)
        compare(key(weeks[4][6].date), "2027-1-2")
        // February 2026 starts on a Sunday and has 28 days: exactly 4 weeks.
        weeks = DateUtils.monthWeeks(2026, 1, 0)
        compare(weeks.length, 4)
        compare(key(weeks[0][0].date), "2026-2-1")
        // Monday start (de_DE): March 2026 needs 6 weeks.
        weeks = DateUtils.monthWeeks(2026, 2, 1)
        compare(weeks.length, 6)
        compare(key(weeks[0][0].date), "2026-2-23")
    }

    function test_addMonths() {
        // Day clamped to the target month, leap years included.
        compare(key(DateUtils.addMonths(new Date(2024, 0, 31), 1)), "2024-2-29")
        compare(key(DateUtils.addMonths(new Date(2025, 0, 31), 1)), "2025-2-28")
        compare(key(DateUtils.addMonths(new Date(2026, 11, 15), 1)), "2027-1-15")
        compare(key(DateUtils.addMonths(new Date(2026, 0, 15), -1)), "2025-12-15")
        compare(key(DateUtils.addDays(new Date(2026, 11, 31), 1)), "2027-1-1")
    }

    function test_addDaysKeepsWallClock() {
        // Across a DST change the time of day stays the same.
        const d = DateUtils.addDays(new Date(2026, 2, 28, 12, 30), 2)
        compare(key(d), "2026-3-30")
        compare(d.getHours(), 12)
        compare(d.getMinutes(), 30)
    }

    function test_weekNumber() {
        // US weeks (Sunday start, week 1 holds January 1st).
        compare(DateUtils.weekNumber(new Date(2026, 11, 27), 0, 1), 1)
        compare(DateUtils.weekNumber(new Date(2026, 11, 20), 0, 1), 52)
        // ISO 8601 (Monday start, week 1 holds January 4th).
        compare(DateUtils.weekNumber(new Date(2026, 11, 28), 1, 4), 53)
        compare(DateUtils.weekNumber(new Date(2027, 0, 4), 1, 4), 1)
        compare(DateUtils.weekNumber(new Date(2021, 0, 3), 1, 4), 53)
    }

    function test_ranges() {
        const a = new Date(2026, 11, 8), b = new Date(2026, 11, 17)
        verify(DateUtils.isDayInRange(new Date(2026, 11, 8, 23, 59), a, b))
        verify(!DateUtils.isDayInRange(new Date(2026, 11, 18), a, b))
        verify(DateUtils.isDayBetween(new Date(2026, 11, 10), a, b, true))
        verify(!DateUtils.isDayBetween(a, a, b, true))
        verify(DateUtils.isDayInRange(new Date(2030, 0, 1), a, null))
    }

    function test_rangeSelection() {
        const d8 = new Date(2026, 11, 8), d17 = new Date(2026, 11, 17), d3 = new Date(2026, 11, 3)
        let next = DateUtils.nextRangeState([null, null], d17, false, "")
        compare(key(next.range[0]), "2026-12-17")
        compare(next.range[1], null)
        // The second click ends the range, in either order.
        next = DateUtils.nextRangeState([d17, null], d8, false, "")
        compare(key(next.range[0]), "2026-12-8")
        compare(key(next.range[1]), "2026-12-17")
        // The same day twice: cleared, unless single-day ranges are allowed.
        next = DateUtils.nextRangeState([d8, null], d8, false, "")
        compare(next.range[0], null)
        next = DateUtils.nextRangeState([d8, null], d8, true, "")
        compare(key(next.range[1]), "2026-12-8")
        // Clicking a boundary of a full range clears it.
        next = DateUtils.nextRangeState([d8, d17], d8, false, "")
        compare(next.range[0], null)
        compare(key(next.range[1]), "2026-12-17")
        // Another day starts over.
        next = DateUtils.nextRangeState([d8, d17], d3, false, "")
        compare(key(next.range[0]), "2026-12-3")
        compare(next.range[1], null)
        // DateRangeInput editing the end: a day before the start swaps sides.
        next = DateUtils.nextRangeState([d8, null], d3, false, "end")
        compare(key(next.range[0]), "2026-12-3")
        compare(key(next.range[1]), "2026-12-8")
        compare(next.boundary, "start")
    }

    function test_time() {
        const min = new Date(2000, 0, 1, 9, 0), max = new Date(2000, 0, 1, 17, 30)
        verify(DateUtils.isTimeInRange(new Date(2026, 5, 1, 12, 0), min, max))
        verify(!DateUtils.isTimeInRange(new Date(2026, 5, 1, 18, 0), min, max))
        compare(DateUtils.getTimeInRange(new Date(2026, 5, 1, 18, 0), min, max).getHours(), 17)
        compare(DateUtils.getTimeInRange(new Date(2026, 5, 1, 7, 0), min, max).getHours(), 9)
        // A max before the min wraps over midnight.
        verify(DateUtils.isTimeInRange(new Date(2026, 5, 1, 23, 0), max, min))
        const dt = DateUtils.getDateTime(new Date(2026, 11, 10), new Date(2000, 0, 1, 14, 35, 7, 9))
        compare(dt.getDate(), 10)
        compare(dt.getHours(), 14)
        compare(dt.getMilliseconds(), 9)
    }

    function test_format() {
        const locale = Qt.locale("en_US")
        compare(DateUtils.format(new Date(2026, 11, 10, 14, 5, 7, 9), DateUtils.defaultFormat("millisecond"), locale),
                "2026-12-10 14:05:07.009")
        compare(DateUtils.parse("", "yyyy-MM-dd", locale), null)
        verify(!DateUtils.isValid(DateUtils.parse("2026-13-45", "yyyy-MM-dd", locale)))
        compare(key(DateUtils.parse("2026-12-10", "yyyy-MM-dd", locale)), "2026-12-10")
        compare(DateUtils.weekdayLabel("Mo."), "Mo")
        compare(DateUtils.weekdayLabel("Sun"), "Su")
    }

    function test_defaultShortcuts() {
        const today = new Date()
        const single = DateUtils.defaultShortcuts(true, false, true)
        compare(single.map(s => s.label), ["Today", "Yesterday", "1 week ago", "1 month ago", "3 months ago", "1 year ago"])
        compare(key(single[1].dateRange[0]), key(DateUtils.addDays(today, -1)))
        // Blueprint's "1 week ago" is six days back (the start of the past 7 days).
        compare(key(single[2].dateRange[0]), key(DateUtils.addDays(today, -6)))
        const ranges = DateUtils.defaultShortcuts(false, false, false)
        compare(ranges.map(s => s.label), ["Past week", "Past month", "Past 3 months", "Past 6 months", "Past year", "Past 2 years"])
        compare(key(ranges[0].dateRange[1]), key(today))
    }
}
