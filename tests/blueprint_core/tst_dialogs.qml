// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// HotkeysDialog grouping and MultistepDialog navigation.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Blueprint

Item {
    id: root
    width: 1000
    height: 700

    HotkeysDialog {
        id: hotkeys
        hotkeys: [
            { combo: "mod+s", label: "Save", group: "Editor" },
            { combo: "shift+?", label: "Shortcuts", global: true },
            { combo: "mod+z", label: "Undo", group: "Editor" },
            { combo: "j", label: "Next", group: "Browsing" },
            { combo: "mod+k", label: "Search", global: true, group: "App" }
        ]
    }

    MultistepDialog {
        id: wizard
        title: "Wizard"
        DialogStep { id: step1; title: "One"; Label { text: "1" } }
        DialogStep { id: step2; title: "Two"; Label { text: "2" } }
        DialogStep { id: step3; title: "Three"; Label { text: "3" } }
    }
    SignalSpy { id: finishedSpy; target: wizard; signalName: "finished" }

    TestCase {
        name: "Dialogs"
        when: windowShown

        function test_hotkeyGroups() {
            const groups = hotkeys.groups
            // Global groups first, then by name; hotkeys keep their order.
            compare(groups.map(g => g.name), ["App", "Global", "Browsing", "Editor"])
            compare(groups[3].hotkeys.map(h => h.label), ["Save", "Undo"])
            compare(hotkeys.title, "Keyboard shortcuts")
            hotkeys.open()
            tryCompare(hotkeys, "opened", true)
            compare(hotkeys.width, 500)
            hotkeys.close()
            tryCompare(hotkeys, "visible", false)
        }

        function test_multistep() {
            wizard.open()
            tryCompare(wizard, "opened", true)
            compare(wizard.width, 800)
            compare(wizard.currentIndex, 0)
            verify(step1.visible)
            verify(!step2.visible)
            wizard.next()
            compare(wizard.currentIndex, 1)
            compare(wizard.lastViewedIndex, 1)
            verify(step2.visible)
            wizard.back()
            compare(wizard.currentIndex, 0)
            compare(wizard.lastViewedIndex, 1, "going back keeps the furthest step")
            wizard.next()
            wizard.next()
            compare(wizard.currentIndex, 2)
            wizard.next()
            compare(wizard.currentIndex, 2, "no step after the last")
            wizard.close()
            tryCompare(wizard, "visible", false)
            compare(wizard.currentIndex, 0, "resetOnClose")
            compare(wizard.lastViewedIndex, 0)
        }
    }
}
