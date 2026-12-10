// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Seeds set on an item reach what its popups hold: popups attach to the
// window's Ant object, so each Facet.Ant popup mirrors its owner's seeds.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Ant

Item {
    id: root
    width: 600
    height: 500

    Item {
        id: seeded
        anchors.fill: parent
        Ant.theme: Ant.Dark
        Ant.primaryColor: "#00b96b"
        Ant.borderRadius: 2

        ComboBox {
            id: combo
            x: 20; y: 20
            model: 40
        }
        Button {
            id: target
            x: 300; y: 20
            text: "Delete"
            Popconfirm { id: popconfirm; title: "Sure?" }
        }
    }

    function findItem(item, test) {
        if (!item)
            return null
        if (test(item))
            return item
        for (let i = 0; i < item.children.length; ++i) {
            const found = findItem(item.children[i], test)
            if (found)
                return found
        }
        return null
    }

    TestCase {
        name: "DropdownSeeds"
        when: windowShown

        function checkSeeds(obj, what) {
            verify(obj !== null, what + " found")
            verify(obj.Ant.dark, what + " is dark")
            compare(obj.Ant.primaryColor, Qt.color("#00b96b"), what + " primary color")
            compare(obj.Ant.borderRadius, 2, what + " border radius")
        }

        function test_comboBoxDropdown() {
            combo.popup.open()
            tryCompare(combo.popup, "opened", true)
            checkSeeds(combo.popup, "the dropdown")
            const bar = findItem(combo.popup.contentItem, item => item instanceof ScrollBar)
            checkSeeds(bar, "the dropdown's scrollbar")
            combo.popup.close()
            tryCompare(combo.popup, "visible", false)
        }

        function test_popconfirmButtons() {
            popconfirm.open()
            tryCompare(popconfirm, "opened", true)
            const ok = findItem(popconfirm.contentItem.parent, item => item.objectName === "okButton")
            checkSeeds(ok, "the OK button")
            popconfirm.close()
            tryCompare(popconfirm, "visible", false)
        }
    }
}
