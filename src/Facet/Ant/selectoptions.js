// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd's option handling (rc-select), shared by Select, AutoComplete and
// Cascader: normalizing `options`, filtering them by the search text and
// flattening groups into dropdown rows.
.pragma library

// Lists may arrive as JS arrays or as converted sequences (QVariantList),
// which Array.isArray does not recognize.
function isList(x) {
    return x !== null && typeof x === "object" && typeof x.length === "number"
}

function toArray(x) {
    if (!isList(x))
        return []
    const a = []
    for (let i = 0; i < x.length; ++i)
        a.push(x[i])
    return a
}

function isGroup(o) {
    return o !== null && typeof o === "object" && isList(o.options)
}

// A string / number option, or { label, value, disabled }, as
// { value, label, disabled, raw }; raw is what the signals report.
function normalize(o) {
    if (o === undefined || o === null)
        return null
    if (typeof o !== "object")
        return { value: o, label: String(o), disabled: false, raw: { value: o, label: String(o) } }
    const label = o.label !== undefined && o.label !== null ? String(o.label) : String(o.value)
    return { value: o.value, label: label, disabled: !!o.disabled, raw: o }
}

// value -> normalized option, over plain options and group children.
function valueMap(options) {
    const map = new Map()
    const add = o => {
        const n = normalize(o)
        if (n && !map.has(n.value))
            map.set(n.value, n)
    }
    for (const o of toArray(options)) {
        if (isGroup(o))
            toArray(o.options).forEach(add)
        else
            add(o)
    }
    return map
}

// The dropdown rows for `options` and the `search` text:
//   { kind: "group" | "option", value, label, disabled, grouped, create, raw }
// Like rc-select, the default filter matches option values (group titles
// for groups) case-insensitively; optionFilterProp names another field;
// filterOption may be false (no filtering) or function(search, option).
// `extraValues` (tags mode) are values to offer as options after the others;
// `createFromSearch` (tags mode) offers the search text itself first.
function buildRows(options, search, filterOption, optionFilterProp, extraValues, createFromSearch) {
    const known = valueMap(options)
    const items = []
    for (const o of toArray(options)) {
        if (isGroup(o)) {
            const children = []
            for (const c of toArray(o.options)) {
                const n = normalize(c)
                if (n)
                    children.push(n)
            }
            items.push({ group: true, label: o.label !== undefined ? String(o.label) : "", raw: o, children: children })
        } else {
            const n = normalize(o)
            if (n)
                items.push(n)
        }
    }
    for (const v of extraValues || [])
        items.push(normalize(v))

    let filtered = items
    if (search.length > 0 && filterOption !== false) {
        const custom = typeof filterOption === "function"
        const upper = search.toUpperCase()
        const prop = optionFilterProp || ""
        const has = x => x !== undefined && x !== null && String(x).toUpperCase().indexOf(upper) >= 0
        const matches = item => {
            if (custom)
                return !!filterOption(search, item.raw)
            if (prop.length > 0)
                return has(item.raw[prop])
            if (item.group)
                return has(item.label)
            return has(item.value)
        }
        filtered = []
        for (const item of items) {
            if (item.group) {
                if (matches(item)) {
                    filtered.push(item)
                } else {
                    const children = item.children.filter(matches)
                    if (children.length > 0)
                        filtered.push({ group: true, label: item.label, raw: item.raw, children: children })
                }
            } else if (matches(item)) {
                filtered.push(item)
            }
        }
    }

    const rows = []
    if (createFromSearch && search.length > 0) {
        const prop = optionFilterProp || ""
        let exists = false
        for (const item of filtered) {
            for (const c of item.group ? item.children : [item]) {
                if (c.value === search || (prop.length > 0 && c.raw[prop] === search))
                    exists = true
            }
        }
        const same = known.get(search)
        if (!exists && !(same && same.disabled))
            rows.push({ kind: "option", value: search, label: search, disabled: false, grouped: false, create: true,
                        raw: { value: search, label: search } })
    }
    for (const item of filtered) {
        if (item.group) {
            rows.push({ kind: "group", label: item.label, disabled: true, grouped: false, create: false, raw: item.raw })
            for (const c of item.children)
                rows.push({ kind: "option", value: c.value, label: c.label, disabled: c.disabled, grouped: true,
                            create: false, raw: c.raw })
        } else {
            rows.push({ kind: "option", value: item.value, label: item.label, disabled: item.disabled, grouped: false,
                        create: false, raw: item.raw })
        }
    }
    return rows
}
