// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The Qt Quick Controls Facet.Ant draws late: DoubleSpinBox (antd
// InputNumber), DelayButton, GroupBox (antd Card), Tumbler and SwipeDelegate.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Ant

Item {
    id: root
    width: 800
    height: 600

    DoubleSpinBox {
        id: decimals
        x: 20
        y: 20
        value: 3.5
        decimals: 1
        stepSize: 0.1
        to: 10
    }
    SpinBox {
        id: integer
        x: 200
        y: 20
        value: 3
        to: 10
    }
    DelayButton {
        id: hold
        x: 20
        y: 80
        text: "Hold"
        delay: 100
    }
    GroupBox {
        id: titled
        x: 20
        y: 140
        width: 300
        title: "Default size card"
        Label { text: "Card content" }
    }
    GroupBox {
        id: small
        x: 340
        y: 140
        width: 300
        title: "Small size card"
        Ant.size: Ant.Small
        Label { text: "Card content" }
    }
    GroupBox {
        id: untitled
        x: 20
        y: 300
        width: 300
        Label { text: "Card content" }
    }
    Tumbler {
        id: tumbler
        x: 400
        y: 300
        model: 10
    }
    SwipeDelegate {
        id: swipe
        x: 20
        y: 420
        width: 300
        text: "Swipe me"
        swipe.right: Rectangle { width: 80; height: swipe.height; anchors.right: parent.right; color: "red" }
    }

    SignalSpy { id: activatedSpy; target: hold; signalName: "activated" }

    TestCase {
        name: "LateControls"
        when: windowShown

        function test_doubleSpinBox() {
            compare(decimals.displayText, "3.5")
            // The antd InputNumber look: 32px high, 90px wide by default.
            compare(decimals.height, 32)
            compare(decimals.implicitBackgroundWidth, 90)
            decimals.increase()
            compare(decimals.value, 3.6)
            compare(decimals.displayText, "3.6")
            decimals.value = 9.95
            decimals.increase()
            compare(decimals.value, 10)
            verify(!decimals.up.indicator.enabled)
            // Same metrics as SpinBox.
            compare(decimals.height, integer.height)
            compare(decimals.leftPadding, integer.leftPadding)
        }

        function test_handlers() {
            // The handler column is hidden until hover or focus, then 22px wide.
            compare(decimals.up.indicator.width, 0)
            decimals.forceActiveFocus()
            tryCompare(decimals.up.indicator, "width", 22)
            tryCompare(decimals.down.indicator, "width", 22)
            compare(decimals.up.indicator.x, decimals.width - 22 - 1)
            decimals.focus = false
            tryCompare(decimals.up.indicator, "width", 0)
        }

        function test_delayButton() {
            compare(hold.height, 32)
            mousePress(hold)
            tryCompare(hold, "progress", 1, 1000)
            mouseRelease(hold)
            compare(activatedSpy.count, 1)
            verify(hold.checked)
            // Clicking again resets it.
            mouseClick(hold)
            verify(!hold.checked)
            tryCompare(hold, "progress", 0, 1000)
        }

        function test_groupBox() {
            // antd Card: 56px head including its rule, which the body overlaps,
            // and a 24px body padding inside the 1px border.
            compare(titled.topPadding, 1 + 55 + 24)
            compare(titled.leftPadding, 1 + 24)
            compare(titled.bottomPadding, 1 + 24)
            compare(titled.label.x, 25)
            compare(titled.label.height, 55)
            compare(titled.label.font.pixelSize, 16)
            // Small: 38px head, 12px paddings, 14px title.
            compare(small.topPadding, 1 + 37 + 12)
            compare(small.leftPadding, 1 + 12)
            compare(small.label.font.pixelSize, 14)
            // No title, no head.
            compare(untitled.topPadding, 1 + 24)
            verify(!untitled.label.visible)
        }

        function test_tumbler() {
            compare(tumbler.width, 56)
            compare(tumbler.height, 5 * 28)
            compare(tumbler.currentIndex, 0)
            tumbler.currentIndex = 3
            compare(tumbler.currentItem.modelData, 3)
        }

        function test_swipeDelegate() {
            compare(swipe.height, 40)
            // The row is opaque so the swipe actions stay hidden behind it.
            verify(swipe.background.color.a === 1)
            swipe.swipe.open(SwipeDelegate.Right)
            tryCompare(swipe.swipe, "position", -1, 1000)
            swipe.swipe.close()
            tryCompare(swipe.swipe, "position", 0, 1000)
        }
    }
}
