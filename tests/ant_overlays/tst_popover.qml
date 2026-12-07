// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Popover and Popconfirm: click / hover triggers, placement and confirm.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Ant

Item {
    id: root
    width: 600
    height: 400

    Button {
        id: clickTarget
        x: 50; y: 200
        text: "Click"
        Popover { id: clickPopover; trigger: "click"; title: "T"; Label { text: "c" } }
    }
    Button {
        id: hoverTarget
        x: 300; y: 200
        text: "Hover"
        Popover { id: hoverPopover; title: "T"; Label { text: "c" } }
    }
    Button {
        id: confirmTarget
        x: 450; y: 200
        text: "Delete"
        Popconfirm { id: popconfirm; title: "Sure?"; placement: "bottom" }
    }
    SignalSpy { id: confirmedSpy; target: popconfirm; signalName: "confirmed" }

    TestCase {
        name: "PopoverTriggers"
        when: windowShown

        function test_click() {
            verify(!clickPopover.visible)
            mouseClick(clickTarget)
            tryCompare(clickPopover, "visible", true)
            // Placed above the button, 12px away (half arrow + marginXXS).
            compare(clickPopover.y, -clickPopover.height - 12)
            mouseClick(clickTarget)
            tryCompare(clickPopover, "visible", false)
        }

        function test_hover() {
            verify(!hoverPopover.visible)
            mouseMove(hoverTarget, 10, 10)
            tryCompare(hoverPopover, "visible", true, 1000)
            mouseMove(root, 5, 5)
            tryCompare(hoverPopover, "visible", false, 1000)
        }

        function test_popconfirm() {
            mouseClick(confirmTarget)
            tryCompare(popconfirm, "visible", true)
            compare(popconfirm.y, confirmTarget.height + 12)
            // Wait for the enter transition, then click OK (the last button).
            wait(400)
            const ok = findChild(popconfirm.contentItem, "okButton")
            verify(ok !== null, "OK button")
            mouseClick(ok)
            compare(confirmedSpy.count, 1)
            tryCompare(popconfirm, "visible", false)
        }
    }
}
