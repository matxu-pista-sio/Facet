// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The Switch inner content and the Slider / RangeSlider marks: sizes, mark
// parsing and snapping to marks with the pointer and the keyboard.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Ant

Item {
    id: root
    width: 800
    height: 600

    Switch { id: plain; x: 20; y: 20 }
    Switch { id: texted; x: 20; y: 60; checkedText: "Notifications"; uncheckedText: "Off" }
    Switch { id: iconic; x: 20; y: 100; checkedIcon: "CheckOutlined"; uncheckedIcon: "CloseOutlined" }

    Slider {
        id: snapping
        x: 20; y: 150; width: 400
        to: 100
        value: 37
        marks: ({ 0: "0°C", 26: "26°C", 37: "37°C", 100: { label: "100°C", color: "#f50", bold: true } })
        snapMode: Slider.SnapAlways
    }
    Slider {
        id: free
        x: 20; y: 250; width: 400
        to: 100
        stepSize: 1
        value: 37
        marks: [ { value: 50, label: "Half" }, { value: 150, label: "Outside" } ]
    }
    RangeSlider {
        id: range
        x: 20; y: 350; width: 400
        to: 100
        first.value: 26
        second.value: 37
        marks: ({ 0: "0", 26: "26", 37: "37", 100: "100" })
        snapMode: RangeSlider.SnapAlways
    }
    Slider {
        id: vertical
        x: 500; y: 20; height: 300
        orientation: Qt.Vertical
        to: 100
        stepSize: 10
        dots: true
        marks: ({ 0: "Zero", 100: "A hundred" })
    }

    TestCase {
        name: "SwitchAndSliderExtras"
        when: windowShown

        function test_switchWidth() {
            compare(plain.indicator.width, 44)
            verify(texted.indicator.width > 44)
            // innerMinMargin 9 + innerMaxMargin 24 around the wider text.
            compare(texted.indicator.width, texted.indicator.innerWidth + 33)
            compare(iconic.indicator.width, Math.max(44, 12 + 33))
            texted.Ant.size = Ant.Small
            compare(texted.indicator.width, texted.indicator.innerWidth + 6 + 18)
            texted.Ant.size = Ant.Middle
        }

        function test_switchToggles() {
            mouseClick(texted)
            verify(texted.checked)
            mouseClick(texted)
            verify(!texted.checked)
        }

        function test_marksParsing() {
            compare(snapping.__marks.map(m => m.value), [0, 26, 37, 100])
            compare(snapping.__marks[3].label, "100°C")
            compare(snapping.__marks[3].bold, true)
            compare(String(snapping.__marks[3].color), "#f50")
            // Array marks; values outside from..to are dropped.
            compare(free.__marks.map(m => m.label), ["Half"])
            verify(!free.__snapsToMarks)          // stepSize 1, NoSnap
            verify(snapping.__snapsToMarks)
            // Marks need room for their labels below the rail.
            compare(snapping.bottomPadding, 30)
            verify(vertical.rightPadding > 11)
        }

        function test_dragSnaps() {
            snapping.value = 37
            // Press at 30% of the rail: the nearest mark is 26.
            const railX = 5 + 0.30 * (snapping.width - 10)
            mousePress(snapping, railX, snapping.topPadding + 6)
            mouseMove(snapping, railX + 1, snapping.topPadding + 6)
            compare(snapping.value, 26)
            mouseMove(snapping, 5 + 0.9 * (snapping.width - 10), snapping.topPadding + 6)
            compare(snapping.value, 100)
            mouseRelease(snapping, 5 + 0.9 * (snapping.width - 10), snapping.topPadding + 6)
            compare(snapping.value, 100)
        }

        function test_keysStepThroughMarks() {
            snapping.value = 26
            snapping.forceActiveFocus()
            keyClick(Qt.Key_Right)
            compare(snapping.value, 37)
            keyClick(Qt.Key_Up)
            compare(snapping.value, 100)
            keyClick(Qt.Key_Right)          // already at the last mark
            compare(snapping.value, 100)
            keyClick(Qt.Key_Left)
            compare(snapping.value, 37)
            keyClick(Qt.Key_Down)
            compare(snapping.value, 26)
        }

        function test_rangeKeys() {
            range.first.handle.forceActiveFocus()
            verify(range.first.handle.activeFocus)
            keyClick(Qt.Key_Left)
            compare(range.first.value, 0)
            range.second.handle.forceActiveFocus()
            keyClick(Qt.Key_Right)
            compare(range.second.value, 100)
        }

        function test_dotValues() {
            // Every step (0, 10, ..., 100) once, the marks included.
            compare(vertical.__marks.length, 2)
            const dots = vertical.background.children[1].dotValues
            compare(dots.length, 11)
            compare(dots[0], 0)
            compare(dots[10], 100)
        }
    }
}
