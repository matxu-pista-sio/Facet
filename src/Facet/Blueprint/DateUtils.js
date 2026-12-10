.pragma library
// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Date math shared by the Blueprint date and time components. Dates are local
// JS Date objects; day arithmetic goes through the year/month/day fields, so it
// is unaffected by DST shifts. Mirrors @blueprintjs/datetime's DateUtils,
// DateRangeSelectionStrategy and shortcut helpers.

function isDate(d) {
    return d instanceof Date
}

function isValid(d) {
    return d instanceof Date && !isNaN(d.getTime())
}

function clone(d) {
    return isDate(d) ? new Date(d.getTime()) : d
}

// Midnight of the same calendar day.
function startOfDay(d) {
    return new Date(d.getFullYear(), d.getMonth(), d.getDate())
}

function dayKey(d) {
    return d.getFullYear() * 10000 + d.getMonth() * 100 + d.getDate()
}

function isSameDay(a, b) {
    return isValid(a) && isValid(b) && dayKey(a) === dayKey(b)
}

function isSameMonth(a, b) {
    return isValid(a) && isValid(b) && a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth()
}

function isSameTime(a, b) {
    return isValid(a) && isValid(b) && a.getHours() === b.getHours() && a.getMinutes() === b.getMinutes()
           && a.getSeconds() === b.getSeconds() && a.getMilliseconds() === b.getMilliseconds()
}

// -1, 0 or 1, comparing calendar days only.
function compareDay(a, b) {
    const ka = dayKey(a), kb = dayKey(b)
    return ka < kb ? -1 : ka > kb ? 1 : 0
}

// True if `day` lies in [min, max] (calendar days, inclusive); a null bound is open.
function isDayInRange(day, min, max) {
    if (!isValid(day))
        return false
    if (isValid(min) && compareDay(day, min) < 0)
        return false
    if (isValid(max) && compareDay(day, max) > 0)
        return false
    return true
}

// True if `day` lies inside [start, end]; `exclusive` leaves out both ends.
function isDayBetween(day, start, end, exclusive) {
    if (!isValid(day) || !isValid(start) || !isValid(end))
        return false
    const k = dayKey(day), ks = dayKey(start), ke = dayKey(end)
    if (exclusive)
        return ks < k && k < ke
    return ks <= k && k <= ke
}

function monthIndex(year, month) {
    return year * 12 + month
}

// True if the month (year, month) overlaps [min, max].
function isMonthInRange(year, month, min, max) {
    const m = monthIndex(year, month)
    if (isValid(min) && m < monthIndex(min.getFullYear(), min.getMonth()))
        return false
    if (isValid(max) && m > monthIndex(max.getFullYear(), max.getMonth()))
        return false
    return true
}

function daysInMonth(year, month) {
    return new Date(year, month + 1, 0).getDate()
}

// The same wall-clock time `days` calendar days later.
function addDays(d, days) {
    return new Date(d.getFullYear(), d.getMonth(), d.getDate() + days,
                    d.getHours(), d.getMinutes(), d.getSeconds(), d.getMilliseconds())
}

// The same day `months` later, clamped to the length of the target month.
function addMonths(d, months) {
    const target = monthIndex(d.getFullYear(), d.getMonth()) + months
    const year = Math.floor(target / 12), month = target - year * 12
    const day = Math.min(d.getDate(), daysInMonth(year, month))
    return new Date(year, month, day, d.getHours(), d.getMinutes(), d.getSeconds(), d.getMilliseconds())
}

// Blueprint's getDateTime: the calendar day of `date` with the time of `time`
// (midnight when `time` is null).
function getDateTime(date, time) {
    if (!isValid(date))
        return null
    if (!isValid(time))
        return new Date(date.getFullYear(), date.getMonth(), date.getDate(), 0, 0, 0, 0)
    return new Date(date.getFullYear(), date.getMonth(), date.getDate(),
                    time.getHours(), time.getMinutes(), time.getSeconds(), time.getMilliseconds())
}

function hasMonthChanged(prev, next) {
    return isValid(prev) !== isValid(next) || (isValid(next) && next.getMonth() !== prev.getMonth())
}

function hasTimeChanged(prev, next) {
    return isValid(prev) !== isValid(next) || (isValid(next) && !isSameTime(prev, next))
}

function clampDay(d, min, max) {
    if (isValid(min) && d < min)
        return clone(min)
    if (isValid(max) && d > max)
        return clone(max)
    return d
}

function dateBetween(min, max) {
    return new Date(min.getTime() + (max.getTime() - min.getTime()) * 0.5)
}

// DatePicker defaults: January 1st twenty years ago, and six months from now.
function defaultMinDate() {
    const d = new Date()
    d.setFullYear(d.getFullYear() - 20)
    d.setMonth(0, 1)
    return d
}

function defaultMaxDate() {
    const d = new Date()
    d.setMonth(d.getMonth() + 6)
    return d
}

// The month a picker shows first: initialMonth, else the value, else today if
// it is in range, else the middle of [min, max].
function initialMonth(initial, value, min, max) {
    if (isValid(initial))
        return initial
    if (isValid(value))
        return value
    const today = new Date()
    if (isDayInRange(today, min, max))
        return today
    if (isValid(min) && isValid(max))
        return dateBetween(min, max)
    return today
}

// --- Month grid -------------------------------------------------------------

// The weeks react-day-picker shows for a month: from the start of the week of
// the 1st to the end of the week of the last day (4 to 6 rows).
// Returns [[{ date, outside }, ...7], ...].
function monthWeeks(year, month, firstDayOfWeek) {
    const first = new Date(year, month, 1)
    const lead = (first.getDay() - firstDayOfWeek + 7) % 7
    const last = daysInMonth(year, month)
    const total = Math.ceil((lead + last) / 7) * 7
    const weeks = []
    for (let i = 0; i < total; ++i) {
        const d = new Date(year, month, 1 - lead + i)
        if (i % 7 === 0)
            weeks.push([])
        weeks[weeks.length - 1].push({ date: d, outside: d.getMonth() !== month })
    }
    return weeks
}

// Locale week number like date-fns getWeek: weeks start on `weekStartsOn`, and
// week 1 is the week with January `firstWeekContainsDate` (ISO 8601 when
// weeks start on Monday and that day is the 4th; US when Sunday and the 1st).
function weekNumber(date, weekStartsOn, firstWeekContainsDate) {
    function startOfWeek(d) {
        const diff = (d.getDay() - weekStartsOn + 7) % 7
        return new Date(d.getFullYear(), d.getMonth(), d.getDate() - diff)
    }
    function weekYearStart(year) {
        return startOfWeek(new Date(year, 0, firstWeekContainsDate))
    }
    const day = startOfDay(date)
    let year = day.getFullYear()
    if (day >= weekYearStart(year + 1))
        year += 1
    else if (day < weekYearStart(year))
        year -= 1
    const start = weekYearStart(year)
    const days = Math.round((startOfWeek(day) - start) / 86400000)
    return Math.floor(days / 7) + 1
}

// Weekday header label: Blueprint shows two letters ("Su", "Mo", ...).
function weekdayLabel(shortName) {
    const name = String(shortName).replace(/\.$/, "")
    return name.length > 2 ? name.substring(0, 2) : name
}

// --- Formatting -------------------------------------------------------------

// Blueprint's default DateInput formats, by time precision ("" for dates only).
function defaultFormat(timePrecision) {
    switch (timePrecision) {
    case "minute": return "yyyy-MM-dd HH:mm"
    case "second": return "yyyy-MM-dd HH:mm:ss"
    case "millisecond": return "yyyy-MM-dd HH:mm:ss.zzz"
    }
    return "yyyy-MM-dd"
}

function format(date, fmt, locale) {
    return date.toLocaleString(locale, fmt)
}

// Parses `text` with a Qt date format; returns an invalid Date when it does not match.
function parse(text, fmt, locale) {
    if (text.length === 0)
        return null
    return Date.fromLocaleString(locale, text, fmt)
}

// --- Time -------------------------------------------------------------------

// The time of day of `d` on a fixed date, for comparisons.
function timeOnly(d) {
    return new Date(2000, 0, 1, d.getHours(), d.getMinutes(), d.getSeconds(), d.getMilliseconds())
}

function defaultMinTime() {
    return new Date(2000, 0, 1, 0, 0, 0, 0)
}

function defaultMaxTime() {
    return new Date(2000, 0, 1, 23, 59, 59, 999)
}

// Blueprint's isTimeInRange: a max earlier than the min wraps over midnight.
function isTimeInRange(d, min, max) {
    const t = timeOnly(d), lo = timeOnly(min), hi = timeOnly(max)
    if (hi <= lo)
        return t >= lo || t <= hi
    return t >= lo && t <= hi
}

// Blueprint's getTimeInRange: `d` if in range, else the nearest bound.
function getTimeInRange(d, min, max) {
    if (isSameTime(min, max))
        return clone(max)
    if (isTimeInRange(d, min, max))
        return d
    return timeOnly(d) >= timeOnly(max) ? clone(max) : clone(min)
}

// --- Shortcuts --------------------------------------------------------------

// Blueprint's default shortcuts. Each is { label, dateRange: [start, end] };
// DatePicker uses the start date ("1 week ago", ...).
function defaultShortcuts(allowSingleDayRange, hasTimePrecision, singleDate) {
    const today = new Date()
    function make(action) {
        const d = new Date(today.getTime())
        action(d)
        d.setDate(d.getDate() + 1)
        return d
    }
    const tomorrow = make(function (d) {})
    const yesterday = make(function (d) { d.setDate(d.getDate() - 2) })
    const oneWeekAgo = make(function (d) { d.setDate(d.getDate() - 7) })
    const oneMonthAgo = make(function (d) { d.setMonth(d.getMonth() - 1) })
    const threeMonthsAgo = make(function (d) { d.setMonth(d.getMonth() - 3) })
    const sixMonthsAgo = make(function (d) { d.setMonth(d.getMonth() - 6) })
    const oneYearAgo = make(function (d) { d.setFullYear(d.getFullYear() - 1) })
    const twoYearsAgo = make(function (d) { d.setFullYear(d.getFullYear() - 2) })

    const list = []
    if (allowSingleDayRange || singleDate) {
        list.push({ label: qsTr("Today"), dateRange: [today, hasTimePrecision ? tomorrow : today] })
        list.push({ label: qsTr("Yesterday"), dateRange: [yesterday, hasTimePrecision ? today : yesterday] })
    }
    list.push({ label: singleDate ? qsTr("1 week ago") : qsTr("Past week"), dateRange: [oneWeekAgo, today] })
    list.push({ label: singleDate ? qsTr("1 month ago") : qsTr("Past month"), dateRange: [oneMonthAgo, today] })
    list.push({ label: singleDate ? qsTr("3 months ago") : qsTr("Past 3 months"), dateRange: [threeMonthsAgo, today] })
    if (!singleDate)
        list.push({ label: qsTr("Past 6 months"), dateRange: [sixMonthsAgo, today] })
    list.push({ label: singleDate ? qsTr("1 year ago") : qsTr("Past year"), dateRange: [oneYearAgo, today] })
    if (!singleDate)
        list.push({ label: qsTr("Past 2 years"), dateRange: [twoYearsAgo, today] })
    return list
}

// --- Range selection (DateRangeSelectionStrategy) ---------------------------

// Clicking `day` with `range` selected: returns { range, boundary } where
// boundary is "start" or "end", the side the next click will change.
function nextRangeState(range, day, allowSingleDayRange, boundary) {
    if (boundary === "start" || boundary === "end")
        return nextRangeStateForBoundary(range, day, allowSingleDayRange, boundary)
    const start = range[0], end = range[1]
    if (!isValid(start) && !isValid(end))
        return { range: [day, null], boundary: "start" }
    if (isValid(start) && !isValid(end))
        return { range: createRange(day, start, allowSingleDayRange), boundary: "end" }
    if (!isValid(start) && isValid(end))
        return { range: createRange(day, end, allowSingleDayRange), boundary: "start" }
    const isStart = isSameDay(start, day), isEnd = isSameDay(end, day)
    if (isStart && isEnd)
        return { range: [null, null], boundary: "start" }
    if (isStart)
        return { range: [null, end], boundary: "start" }
    if (isEnd)
        return { range: [start, null], boundary: "end" }
    return { range: [day, null], boundary: "start" }
}

function createRange(a, b, allowSingleDayRange) {
    if (!allowSingleDayRange && isSameDay(a, b))
        return [null, null]
    return a < b ? [a, b] : [b, a]
}

function rangeFor(boundary, date, other) {
    return boundary === "start" ? [date, other] : [other, date]
}

// DateRangeInput: the next state when the start or the end field is active.
function nextRangeStateForBoundary(range, day, allowSingleDayRange, boundary) {
    const other = boundary === "start" ? "end" : "start"
    const bDate = boundary === "start" ? range[0] : range[1]
    const oDate = boundary === "start" ? range[1] : range[0]
    const overlaps = function (d, o) { return boundary === "start" ? d > o : d < o }
    if (!isValid(bDate) && !isValid(oDate))
        return { range: rangeFor(boundary, day, null), boundary: boundary }
    if (isValid(bDate) && !isValid(oDate))
        return { range: rangeFor(boundary, isSameDay(bDate, day) ? null : day, null), boundary: boundary }
    if (!isValid(bDate) && isValid(oDate)) {
        if (isSameDay(day, oDate)) {
            return allowSingleDayRange ? { range: rangeFor(boundary, oDate, oDate), boundary: boundary }
                                       : { range: rangeFor(boundary, null, null), boundary: other }
        }
        if (overlaps(day, oDate))
            return { range: rangeFor(boundary, oDate, day), boundary: other }
        return { range: rangeFor(boundary, day, oDate), boundary: boundary }
    }
    if (isSameDay(bDate, day)) {
        const single = isSameDay(bDate, oDate)
        return { range: rangeFor(boundary, null, single ? null : oDate), boundary: boundary }
    }
    if (isSameDay(day, oDate)) {
        return allowSingleDayRange ? { range: rangeFor(boundary, oDate, oDate), boundary: boundary }
                                   : { range: rangeFor(boundary, bDate, null), boundary: other }
    }
    if (overlaps(day, oDate))
        return { range: rangeFor(boundary, day, null), boundary: boundary }
    return { range: rangeFor(boundary, day, oDate), boundary: boundary }
}
