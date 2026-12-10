// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd slider marks for Slider and RangeSlider: parsing `marks`, the dot
// positions and snapping to marks.
.pragma library

function isList(x) {
    return x !== null && typeof x === "object" && typeof x.length === "number"
}

// One mark: a label string, or { label, color, bold } (antd's
// { label, style: { color, fontWeight } } works too).
function parseMark(value, m) {
    const mark = { value: Number(value), label: "", color: undefined, bold: false }
    if (m !== null && typeof m === "object") {
        mark.label = m.label !== undefined && m.label !== null ? String(m.label) : ""
        const style = m.style !== null && typeof m.style === "object" ? m.style : {}
        const color = m.color !== undefined ? m.color : style.color
        if (color !== undefined && color !== null)
            mark.color = color
        const weight = m.bold ? 700 : style.fontWeight === "bold" ? 700 : Number(style.fontWeight || 0)
        mark.bold = weight >= 600
    } else if (m !== undefined && m !== null) {
        mark.label = String(m)
    }
    return mark
}

// `marks` as an object { value: mark } (antd) or an array of
// { value, label, color, bold }; sorted, inside [from, to].
function parse(marks, from, to) {
    const out = []
    if (marks === undefined || marks === null)
        return out
    if (isList(marks)) {
        for (let i = 0; i < marks.length; ++i) {
            const m = marks[i]
            if (m !== null && typeof m === "object" && m.value !== undefined)
                out.push(parseMark(m.value, m))
        }
    } else if (typeof marks === "object") {
        for (const key in marks)
            out.push(parseMark(key, marks[key]))
    }
    const lo = Math.min(from, to), hi = Math.max(from, to)
    return out.filter(m => !isNaN(m.value) && m.value >= lo && m.value <= hi).sort((a, b) => a.value - b.value)
}

// The dot values: every mark, plus every step when `dots` is set.
function dotValues(marks, dots, from, to, stepSize) {
    const values = marks.map(m => m.value)
    if (dots && stepSize > 0) {
        const lo = Math.min(from, to), hi = Math.max(from, to)
        const n = Math.floor((hi - lo) / stepSize + 1e-9)
        for (let i = 0; i <= n && i <= 1000; ++i)
            values.push(lo + i * stepSize)
    }
    const unique = []
    values.sort((a, b) => a - b).forEach(v => {
        if (unique.length === 0 || Math.abs(unique[unique.length - 1] - v) > 1e-9)
            unique.push(v)
    })
    return unique
}

// The mark nearest to v.
function nearest(marks, v) {
    let best = v, distance = Infinity
    for (const m of marks) {
        const d = Math.abs(m.value - v)
        if (d < distance) {
            distance = d
            best = m.value
        }
    }
    return best
}

// The next mark after `previous` in the direction v moved (keyboard steps).
function step(marks, previous, v) {
    if (v > previous) {
        for (const m of marks) {
            if (m.value > previous + 1e-9)
                return m.value
        }
        return previous
    }
    if (v < previous) {
        for (let i = marks.length - 1; i >= 0; --i) {
            if (marks[i].value < previous - 1e-9)
                return marks[i].value
        }
        return previous
    }
    return nearest(marks, v)
}
