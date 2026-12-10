// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The color a ColorPicker edits, kept as HSB (hue, saturation, brightness)
// plus alpha so the hue survives grays and black, with the conversions and
// text formats of antd's color picker (@ant-design/fast-color):
//   hex  "#1677FF", or "#1677FF,50%" when translucent
//   rgb  "rgb(22,119,255)" / "rgba(22,119,255,0.5)"
//   hsb  "hsb(215, 91%, 100%)" / "hsba(215, 91%, 100%, 0.50)"
// A cleared color (antd's `cleared`, allowClear) has hasValue false and
// reads "Transparent".
import QtQuick

QtObject {
    id: root

    property real hue: 0            // 0..360
    property real saturation: 0     // 0..1
    property real brightness: 0     // 0..1
    property real alpha: 1          // 0..1
    property bool hasValue: true

    readonly property var rgb: hsbToRgb(hue, saturation, brightness)
    readonly property color color: hasValue ? Qt.rgba(rgb[0] / 255, rgb[1] / 255, rgb[2] / 255, alpha)
                                            : Qt.rgba(0, 0, 0, 0)
    readonly property color opaqueColor: Qt.rgba(rgb[0] / 255, rgb[1] / 255, rgb[2] / 255, 1)
    // The pure hue (saturation and brightness 100%): the palette's base.
    readonly property color hueColor: {
        const c = hsbToRgb(hue, 1, 1)
        return Qt.rgba(c[0] / 255, c[1] / 255, c[2] / 255, 1)
    }

    // ------------------------------------------------------------ setters

    // Takes a QML color (or a color string). A gray keeps the current hue.
    function setColor(value) {
        const c = Qt.color(value)
        setRgba(Math.round(c.r * 255), Math.round(c.g * 255), Math.round(c.b * 255), cleanAlpha(c.a))
    }

    function setRgba(r, g, b, a) {
        const hsb = rgbToHsb(r, g, b)
        if (hsb.s > 0)
            hue = hsb.h
        saturation = hsb.s
        brightness = hsb.b
        alpha = a
        hasValue = true
    }

    function setHsb(h, s, b) {
        hue = Math.max(0, Math.min(360, h))
        saturation = Math.max(0, Math.min(1, s))
        brightness = Math.max(0, Math.min(1, b))
        hasValue = true
    }

    // antd's clear: transparent black, the hue back to red.
    function clear() {
        hue = 0
        saturation = 0
        brightness = 0
        alpha = 0
        hasValue = false
    }

    // Parses "1677ff", "#1677FF" or "1677ff80" (6 or 8 hex digits).
    // Returns { r, g, b, a } or null.
    function parseHex(text) {
        const hex = String(text).replace(/[^0-9a-f]/gi, "")
        if (hex.length !== 6 && hex.length !== 8)
            return null
        const n = i => parseInt(hex.substr(i, 2), 16)
        return { r: n(0), g: n(2), b: n(4), a: hex.length === 8 ? n(6) / 255 : 1 }
    }

    // ------------------------------------------------------------ formats

    // "#1677ff", plus two alpha digits when translucent and withAlpha.
    function hexString(withAlpha) {
        const h = v => (v < 16 ? "0" : "") + v.toString(16)
        let s = "#" + h(rgb[0]) + h(rgb[1]) + h(rgb[2])
        if (withAlpha && alpha < 1)
            s += h(Math.round(alpha * 255))
        return s
    }

    function rgbString() {
        return alpha !== 1 ? "rgba(" + rgb[0] + "," + rgb[1] + "," + rgb[2] + "," + alpha + ")"
                           : "rgb(" + rgb[0] + "," + rgb[1] + "," + rgb[2] + ")"
    }

    function hsbString() {
        const head = Math.round(hue) + ", " + Math.round(saturation * 100) + "%, " + Math.round(brightness * 100) + "%"
        return alpha === 1 ? "hsb(" + head + ")" : "hsba(" + head + ", " + alpha.toFixed(alpha === 0 ? 0 : 2) + ")"
    }

    // The trigger text of antd's showText for a format.
    function text(format) {
        if (!hasValue)
            return qsTr("Transparent")
        if (format === "rgb")
            return rgbString()
        if (format === "hsb")
            return hsbString()
        const percent = Math.round(alpha * 100)
        return percent < 100 ? hexString(false).toUpperCase() + "," + percent + "%"
                             : hexString(true).toUpperCase()
    }

    // ------------------------------------------------------------ math

    // FastColor.fromHsv: h 0..360, s and b 0..1 -> [r, g, b] in 0..255.
    function hsbToRgb(h, s, b) {
        h = ((h % 360) + 360) % 360
        const v = Math.round(b * 255)
        if (s <= 0)
            return [v, v, v]
        const hh = h / 60
        const i = Math.floor(hh)
        const ff = hh - i
        const p = Math.round(b * (1 - s) * 255)
        const q = Math.round(b * (1 - s * ff) * 255)
        const t = Math.round(b * (1 - s * (1 - ff)) * 255)
        switch (i) {
        case 0: return [v, t, p]
        case 1: return [q, v, p]
        case 2: return [p, v, t]
        case 3: return [p, q, v]
        case 4: return [t, p, v]
        default: return [v, p, q]
        }
    }

    // FastColor.toHsv: r, g, b in 0..255 -> { h: 0..360, s, b: 0..1 }. The hue
    // is kept exact (FastColor rounds it, but only for display) so that the
    // color converts back to the same r, g, b.
    function rgbToHsb(r, g, b) {
        const max = Math.max(r, g, b)
        const min = Math.min(r, g, b)
        const delta = max - min
        let h = 0
        if (delta !== 0) {
            h = 60 * (r === max ? (g - b) / delta + (g < b ? 6 : 0)
                      : g === max ? (b - r) / delta + 2
                      : (r - g) / delta + 4)
        }
        return { h: h, s: max === 0 ? 0 : delta / max, b: max / 255 }
    }

    // QColor keeps 16 bits per channel; snap an alpha that came from a
    // percentage back to it (0.500007 -> 0.5).
    function cleanAlpha(a) {
        const percent = Math.round(a * 100) / 100
        return Math.abs(percent - a) < 0.002 ? percent : Math.round(a * 10000) / 10000
    }

    // antd isBright(): where the preset check mark turns dark. `background` is
    // what a translucent color sits on (colorBgElevated).
    function isBright(value, background) {
        const c = Qt.color(value)
        const bg = Qt.color(background)
        if (c.a <= 0.5) {
            const a = c.a + bg.a * (1 - c.a)
            const mix = k => a === 0 ? 0 : (c[k] * c.a + bg[k] * bg.a * (1 - c.a)) / a
            return Math.max(mix("r"), mix("g"), mix("b")) > 0.5
        }
        return (c.r * 0.299 + c.g * 0.587 + c.b * 0.114) * 255 > 192
    }
}
