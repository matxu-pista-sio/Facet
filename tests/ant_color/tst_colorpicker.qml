// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// ColorPicker: antd's color math and text formats, and editing through the
// panel (palette, sliders, hex / rgb / alpha inputs, presets, clear).
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Ant

Item {
    id: root
    width: 800
    height: 600

    ColorPicker {
        id: picker
        x: 20
        y: 20
        value: "#1677ff"
        allowClear: true
        // QML colors: a translucent one is #AARRGGBB.
        presets: [ { label: "Recommended", colors: ["#F5222D", "#52C41A", "#4D1677FF"] } ]
    }
    ColorPicker {
        id: plain
        x: 400
        y: 20
    }

    SignalSpy { id: changedSpy; target: picker; signalName: "changed" }
    SignalSpy { id: completeSpy; target: picker; signalName: "changeComplete" }
    SignalSpy { id: clearedSpy; target: picker; signalName: "cleared" }

    TestCase {
        name: "ColorModel"
        when: windowShown

        readonly property var model: plain.__model

        function test_hsbRoundTrip_data() {
            return [
                { tag: "antd blue", hex: "#1677ff", hsb: "hsb(215, 91%, 100%)" },
                { tag: "red", hex: "#ff0000", hsb: "hsb(0, 100%, 100%)" },
                { tag: "green", hex: "#52c41a", hsb: "hsb(100, 87%, 77%)" },
                { tag: "gray", hex: "#808080", hsb: "hsb(0, 0%, 50%)" },
                { tag: "black", hex: "#000000", hsb: "hsb(0, 0%, 0%)" },
                { tag: "white", hex: "#ffffff", hsb: "hsb(0, 0%, 100%)" },
                { tag: "purple", hex: "#722ed1", hsb: "hsb(265, 78%, 82%)" }
            ]
        }
        function test_hsbRoundTrip(data) {
            model.hue = 0
            model.setColor(data.hex)
            compare(model.hexString(false), data.hex)
            compare(model.hsbString(), data.hsb)
            const rgb = model.hsbToRgb(model.hue, model.saturation, model.brightness)
            const back = model.rgbToHsb(rgb[0], rgb[1], rgb[2])
            compare(model.hsbToRgb(back.h, back.s, back.b), rgb)
        }

        function test_grayKeepsHue() {
            model.setColor("#1677ff")
            compare(Math.round(model.hue), 215)
            model.setHsb(model.hue, 0, 0.5)
            compare(model.hexString(false), "#808080")
            model.setColor(model.color)
            compare(Math.round(model.hue), 215)
        }

        function test_textFormats() {
            model.setColor("#1677ff")
            compare(model.text("hex"), "#1677FF")
            compare(model.text("rgb"), "rgb(22,119,255)")
            compare(model.text("hsb"), "hsb(215, 91%, 100%)")
            model.setColor(Qt.rgba(22 / 255, 119 / 255, 1, 0.5))
            compare(model.alpha, 0.5)
            compare(model.text("hex"), "#1677FF,50%")
            compare(model.text("rgb"), "rgba(22,119,255,0.5)")
            compare(model.text("hsb"), "hsba(215, 91%, 100%, 0.50)")
            compare(model.hexString(true), "#1677ff80")
            model.clear()
            compare(model.text("hex"), "Transparent")
            verify(!model.hasValue)
            compare(model.color.a, 0)
        }

        function test_parseHex() {
            compare(model.parseHex("1677ff"), { r: 22, g: 119, b: 255, a: 1 })
            compare(model.parseHex("#1677FF"), { r: 22, g: 119, b: 255, a: 1 })
            const c = model.parseHex("1677ff80")
            compare(c.r, 22)
            compare(c.a, 128 / 255)
            compare(model.parseHex("1677f"), null)
            compare(model.parseHex("1677fff"), null)
        }

        function test_isBright() {
            verify(model.isBright("#fadb14", "#ffffff"))
            verify(!model.isBright("#1677ff", "#ffffff"))
            // Translucent colors are judged over the background.
            verify(model.isBright("#1677ff4d", "#ffffff"))
            verify(!model.isBright("#1677ff4d", "#1f1f1f"))
        }
    }

    TestCase {
        name: "ColorPickerPanel"
        when: windowShown

        function init() {
            picker.value = "#1677ff"
            picker.format = "hex"
            changedSpy.clear()
            completeSpy.clear()
            clearedSpy.clear()
        }
        function cleanup() {
            picker.open = false
            tryCompare(findChild(picker, "colorPickerPopup"), "visible", false)
        }

        // Finds an item of the open panel by objectName (Repeater delegates
        // are not QObject children, so findChild() misses them).
        function panelItem(name) {
            const search = item => {
                if (!item)
                    return null
                if (item.objectName === name)
                    return item
                for (let i = 0; i < item.children.length; ++i) {
                    const found = search(item.children[i])
                    if (found)
                        return found
                }
                return null
            }
            return search(findChild(picker, "colorPickerPopup").contentItem)
        }

        // Drags from (x, y) to beyond (toX, toY), which the palette clamps.
        function drag(item, x, y, toX, toY) {
            mousePress(item, x, y)
            mouseMove(item, toX, toY)
            mouseRelease(item, toX, toY)
        }

        function openPanel() {
            mouseClick(picker)
            const popup = findChild(picker, "colorPickerPopup")
            tryCompare(popup, "opened", true)
            verify(picker.open)
            return popup
        }

        function test_trigger() {
            compare(picker.width, 32)
            compare(picker.height, 32)
            verify(!picker.open)
            openPanel()
            mouseClick(picker)
            tryCompare(picker, "open", false)
        }

        function test_palette() {
            openPanel()
            const palette = findChild(picker, "colorPalette")
            verify(palette)
            compare(palette.width, 234)
            compare(palette.height, 160)
            // Top-right corner: the pure hue.
            drag(palette, palette.width - 2, 2, palette.width + 20, -20)
            verify(changedSpy.count >= 1)
            compare(completeSpy.count, 1)
            compare(Math.round(picker.__model.hue), 215)
            compare(picker.__model.saturation, 1)
            compare(picker.__model.brightness, 1)
            compare(picker.value.toString(), "#006aff")
            // Below the bottom edge: black, hue kept.
            drag(palette, palette.width / 2, palette.height - 2, palette.width / 2, palette.height + 20)
            compare(picker.__model.text("hex"), "#000000")
            compare(Math.round(picker.__model.hue), 215)
        }

        function test_hueSlider() {
            openPanel()
            const hue = findChild(picker, "hueSlider")
            mouseClick(hue, 0, hue.height / 2)
            compare(picker.__model.hue, 0)
            compare(picker.__model.text("hex"), "#FF1616")
            hue.forceActiveFocus()
            keyClick(Qt.Key_Right)
            compare(picker.__model.hue, 1)
            keyClick(Qt.Key_End)
            compare(picker.__model.hue, 360)
        }

        function test_alpha() {
            openPanel()
            const alpha = findChild(picker, "alphaSlider")
            alpha.forceActiveFocus()
            keyClick(Qt.Key_Left)
            compare(picker.__model.alpha, 0.99)
            compare(picker.__model.text("hex"), "#1677FF,99%")
            keyClick(Qt.Key_Home)
            compare(picker.value.a, 0)
            const input = findChild(picker, "alphaInput")
            compare(input.displayText, "0%")
            input.forceActiveFocus()
            input.contentItem.selectAll()
            typeText("50")
            keyClick(Qt.Key_Return)
            compare(picker.__model.alpha, 0.5)
            compare(picker.value.toString(), "#801677ff")
            compare(input.displayText, "50%")
            keyClick(Qt.Key_Up)
            compare(picker.__model.text("hex"), "#1677FF,51%")
        }

        function typeText(text) {
            for (const ch of text)
                keyClick(ch)
        }

        function test_hexInput() {
            openPanel()
            const hex = findChild(picker, "hexInput")
            compare(hex.text, "1677ff")
            hex.forceActiveFocus()
            hex.selectAll()
            typeText("52c41a")
            compare(picker.value.toString(), "#52c41a")
            compare(changedSpy.count, 1)
            // Incomplete input does not change the color.
            hex.selectAll()
            typeText("12")
            compare(picker.value.toString(), "#52c41a")
            // Like antd, the field keeps six digits: more typed ones are dropped.
            hex.selectAll()
            typeText("1677ff80")
            compare(picker.__model.text("hex"), "#1677FF")
            compare(hex.text, "1677ff")
        }

        function test_formats() {
            openPanel()
            picker.format = "rgb"
            const r = panelItem("rgb0")
            const g = panelItem("rgb1")
            const b = panelItem("rgb2")
            verify(r.visible)
            compare([r.value, g.value, b.value], [22, 119, 255])
            r.forceActiveFocus()
            keyClick(Qt.Key_Up)
            compare(picker.value.toString(), "#1777ff")
            picker.format = "hsb"
            const h = panelItem("hsb0")
            const sat = panelItem("hsb1")
            const bri = panelItem("hsb2")
            verify(h.visible)
            verify(!r.visible)
            compare(h.value, Math.round(picker.__model.hue))
            compare(sat.displayText, Math.round(picker.__model.saturation * 100) + "%")
            compare(bri.displayText, "100%")
            // Brightness down by one: the color follows.
            bri.forceActiveFocus()
            keyClick(Qt.Key_Down)
            compare(Math.round(picker.__model.brightness * 100), 99)
            compare(bri.displayText, "99%")
        }

        function test_presets() {
            openPanel()
            const swatch = panelItem("preset:#f5222d")
            verify(swatch)
            mouseClick(swatch)
            compare(picker.value.toString(), "#f5222d")
            compare(completeSpy.count, 1)
            // A translucent preset keeps its alpha.
            mouseClick(panelItem("preset:#4d1677ff"))
            compare(picker.__model.text("hex"), "#1677FF,30%")
        }

        function test_clear() {
            openPanel()
            mouseClick(findChild(picker, "clearSwatch"))
            compare(clearedSpy.count, 1)
            verify(!picker.hasValue)
            compare(picker.value.a, 0)
            compare(picker.__model.text("hex"), "Transparent")
            // Dragging in the palette brings back an opaque color.
            const palette = findChild(picker, "colorPalette")
            drag(palette, palette.width - 2, 2, palette.width + 20, -20)
            verify(picker.hasValue)
            compare(picker.value.a, 1)
            compare(picker.__model.text("hex"), "#FF0000")
        }

        function test_externalValue() {
            picker.value = "#722ed1"
            compare(picker.__model.hsbString(), "hsb(265, 78%, 82%)")
            picker.hasValue = false
            compare(picker.__model.text("hex"), "Transparent")
            picker.hasValue = true
            compare(picker.__model.text("hex"), "#722ED1")
            compare(changedSpy.count, 0)
        }
    }
}
