// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Date arithmetic, formatting and parsing shared by DatePicker, RangePicker,
// TimePicker and CalendarView. Dates are local JS Dates. Day arithmetic goes
// through the Date(y, m, d) constructor, so it stays right across month
// ends, leap years and DST changes; day differences are counted on UTC day
// numbers, which have no DST.
//
// Format strings are Qt's (Date.toLocaleString / QDateTime::toString) plus
// the antd tokens Qt does not have: `gggg` (week-based year), `ww` / `w`
// (week of the year, padded / unpadded), `wo` (week with an English
// ordinal: "51st") and `q` (quarter). Weeks start on the locale's first day
// of the week. With a Monday start they are ISO 8601 weeks (week 1 holds
// January 4th); otherwise week 1 is the week holding January 1st, like
// dayjs for en-US.
import QtQuick

QtObject {
    id: root

    // Month and day names, first day of the week.
    property var locale: Qt.locale()

    // ---- Construction and comparison -----------------------------------

    function isDate(d: var): bool {
        return d instanceof Date && !isNaN(d.getTime())
    }
    function copy(d: var): var {
        return isDate(d) ? new Date(d.getTime()) : null
    }
    function startOfDay(d: var): var {
        return new Date(d.getFullYear(), d.getMonth(), d.getDate())
    }
    // d + n days, keeping the time of day.
    function addDays(d: var, n: int): var {
        return new Date(d.getFullYear(), d.getMonth(), d.getDate() + n,
                        d.getHours(), d.getMinutes(), d.getSeconds(), d.getMilliseconds())
    }
    // d + n months; the day is clamped to the target month (Jan 31 + 1 = Feb 28/29).
    function addMonths(d: var, n: int): var {
        const total = d.getFullYear() * 12 + d.getMonth() + n
        const y = Math.floor(total / 12)
        const m = total - y * 12
        const day = Math.min(d.getDate(), daysInMonth(y, m))
        return new Date(y, m, day, d.getHours(), d.getMinutes(), d.getSeconds(), d.getMilliseconds())
    }
    function addYears(d: var, n: int): var {
        return addMonths(d, n * 12)
    }
    function daysInMonth(year: int, month: int): int {
        return new Date(year, month + 1, 0).getDate()
    }
    // Days since 1970-01-01 of the calendar date, independent of DST.
    function dayNumber(d: var): int {
        return Math.round(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) / 86400000)
    }
    function quarter(d: var): int {
        return Math.floor(d.getMonth() / 3) + 1
    }
    function decadeStart(year: int): int {
        return Math.floor(year / 10) * 10
    }
    function centuryStart(year: int): int {
        return Math.floor(year / 100) * 100
    }

    // Compares two dates at a granularity: "date", "week", "month",
    // "quarter", "year" or "decade". Returns <0, 0 or >0.
    function compare(a: var, b: var, unit: string): int {
        switch (unit) {
        case "week":
            return dayNumber(weekStart(a)) - dayNumber(weekStart(b))
        case "month":
            return (a.getFullYear() - b.getFullYear()) * 12 + a.getMonth() - b.getMonth()
        case "quarter":
            return (a.getFullYear() - b.getFullYear()) * 4 + quarter(a) - quarter(b)
        case "year":
            return a.getFullYear() - b.getFullYear()
        case "decade":
            return decadeStart(a.getFullYear()) - decadeStart(b.getFullYear())
        default:
            return dayNumber(a) - dayNumber(b)
        }
    }
    function same(a: var, b: var, unit: string): bool {
        return isDate(a) && isDate(b) && compare(a, b, unit) === 0
    }
    // a <= d <= b at the granularity (a and b in any order).
    function between(d: var, a: var, b: var, unit: string): bool {
        if (!isDate(d) || !isDate(a) || !isDate(b))
            return false
        const lo = compare(a, b, unit) <= 0 ? a : b
        const hi = lo === a ? b : a
        return compare(d, lo, unit) >= 0 && compare(d, hi, unit) <= 0
    }
    // The first instant of the unit holding d ("date", "week", "month", ...).
    function startOf(d: var, unit: string): var {
        switch (unit) {
        case "week":
            return weekStart(d)
        case "month":
            return new Date(d.getFullYear(), d.getMonth(), 1)
        case "quarter":
            return new Date(d.getFullYear(), (quarter(d) - 1) * 3, 1)
        case "year":
            return new Date(d.getFullYear(), 0, 1)
        case "decade":
            return new Date(decadeStart(d.getFullYear()), 0, 1)
        default:
            return startOfDay(d)
        }
    }
    // The last day of the unit holding d.
    function endOf(d: var, unit: string): var {
        switch (unit) {
        case "week":
            return addDays(weekStart(d), 6)
        case "month":
            return new Date(d.getFullYear(), d.getMonth() + 1, 0)
        case "quarter":
            return new Date(d.getFullYear(), quarter(d) * 3, 0)
        case "year":
            return new Date(d.getFullYear(), 11, 31)
        case "decade":
            return new Date(decadeStart(d.getFullYear()) + 9, 11, 31)
        default:
            return startOfDay(d)
        }
    }
    // A copy of `date` with the time of day of `time` (either may be null).
    function withTime(date: var, time: var): var {
        if (!isDate(date))
            return null
        if (!isDate(time))
            return new Date(date.getFullYear(), date.getMonth(), date.getDate())
        return new Date(date.getFullYear(), date.getMonth(), date.getDate(),
                        time.getHours(), time.getMinutes(), time.getSeconds())
    }

    // ---- Weeks -------------------------------------------------------------

    function firstDayOfWeek(): int {
        // Qt's Locale.Sunday is 0, like Date.getDay().
        const fd = locale ? locale.firstDayOfWeek : 0
        return fd % 7
    }
    // The first day of the locale week holding d (at midnight).
    function weekStart(d: var): var {
        const diff = (d.getDay() - firstDayOfWeek() + 7) % 7
        return new Date(d.getFullYear(), d.getMonth(), d.getDate() - diff)
    }
    // Minimal days of a year in its first week: 4 (ISO) for Monday weeks, else 1.
    function __minimalDays(): int {
        return firstDayOfWeek() === 1 ? 4 : 1
    }
    function weekYear(d: var): int {
        return addDays(weekStart(d), 7 - __minimalDays()).getFullYear()
    }
    // The first day of week 1 of a week-based year.
    function firstWeekStart(year: int): var {
        return weekStart(new Date(year, 0, __minimalDays()))
    }
    function weekNumber(d: var): int {
        const first = firstWeekStart(weekYear(d))
        return Math.floor((dayNumber(weekStart(d)) - dayNumber(first)) / 7) + 1
    }
    function ordinal(n: int): string {
        if (!locale || !String(locale.name).startsWith("en"))
            return String(n)
        const r = n % 100
        if (r >= 11 && r <= 13)
            return n + "th"
        switch (n % 10) {
        case 1: return n + "st"
        case 2: return n + "nd"
        case 3: return n + "rd"
        default: return n + "th"
        }
    }

    // ---- Formatting and parsing -------------------------------------------

    // Formats d with a Qt format string extended with gggg / ww / w / wo / q,
    // or calls `format` when it is a function.
    function format(d: var, format: var): string {
        if (!isDate(d))
            return ""
        if (typeof format === "function")
            return String(format(d))
        const f = String(format)
        let out = ""
        let i = 0
        while (i < f.length) {
            const c = f[i]
            if (c === "'") {
                // Quoted literal: copy through to the closing quote ('' is a quote).
                let j = i + 1
                while (j < f.length && !(f[j] === "'" && f[j + 1] !== "'"))
                    j += f[j] === "'" ? 2 : 1
                out += f.slice(i, j + 1)
                i = j + 1
                continue
            }
            let run = 1
            while (i + run < f.length && f[i + run] === c)
                ++run
            if (c === "g") {
                out += "'" + weekYear(d) + "'"
            } else if (c === "w") {
                const w = weekNumber(d)
                if (f[i + run] === "o") {
                    out += "'" + ordinal(w) + "'"
                    ++run
                } else {
                    out += "'" + (run >= 2 && w < 10 ? "0" + w : String(w)) + "'"
                }
            } else if (c === "q") {
                out += "'" + quarter(d) + "'"
            } else {
                out += f.slice(i, i + run)
            }
            i += run
        }
        return d.toLocaleString(locale, out)
    }

    // Parses text written in `format`; returns null unless formatting the
    // result gives the same text back (strict, like antd).
    function parse(text: string, format: var): var {
        const t = String(text).trim()
        if (t.length === 0 || typeof format === "function")
            return null
        const f = String(format)
        let d = null
        if (/(^|[^'])(g|w)/.test(f.replace(/'[^']*'/g, ""))) {
            // Week formats: the week-based year and the week number.
            const m = /(\d{4})\D+(\d{1,2})/.exec(t)
            if (m) {
                const year = parseInt(m[1], 10), week = parseInt(m[2], 10)
                d = addDays(firstWeekStart(year), (week - 1) * 7)
            }
        } else if (/q/.test(f.replace(/'[^']*'/g, ""))) {
            const m = /(\d{4})\D+([1-4])/.exec(t)
            if (m)
                d = new Date(parseInt(m[1], 10), (parseInt(m[2], 10) - 1) * 3, 1)
        } else {
            d = Date.fromLocaleString(locale, t, f)
        }
        if (!isDate(d) || this.format(d, f) !== t)
            return null
        return d
    }
}
