// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Editable card tabs: close buttons, the add button and the Delete key.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Ant

Item {
    id: root
    width: 600
    height: 200

    ListModel {
        id: tabs
        ListElement { title: "Tab 1"; fixed: false }
        ListElement { title: "Tab 2"; fixed: false }
        ListElement { title: "Tab 3"; fixed: true }
    }

    TabBar {
        id: bar
        width: 500
        editable: true
        onAddRequested: tabs.append({ title: "New", fixed: false })
        Repeater {
            model: tabs
            delegate: TabButton {
                required property int index
                required property string title
                required property bool fixed
                objectName: "tab:" + title
                text: title
                closable: !fixed
                onCloseRequested: tabs.remove(index)
            }
        }
    }
    TabBar {
        id: lineBar
        y: 100
        TabButton { id: lineTab; text: "Line" }
    }

    TestCase {
        name: "EditableTabs"
        when: windowShown

        function test_close() {
            const tab = findChild(bar, "tab:Tab 2")
            verify(tab !== null)
            verify(tab.closable)
            const close = findChild(tab, "tabCloseButton")
            verify(close !== null)
            verify(close.visible)
            // The close button sits paddingXS after the label.
            verify(close.x > tab.contentItem.width - close.width - 4)
            const before = bar.currentIndex
            const count = tabs.count
            mouseClick(close)
            compare(tabs.count, count - 1)
            compare(bar.currentIndex, before)        // closing did not select it
            // A tab with closable: false has no close button.
            const fixedTab = findChild(bar, "tab:Tab 3")
            verify(!findChild(fixedTab, "tabCloseButton").visible)
        }

        function test_add() {
            const count = tabs.count
            const add = bar.contentItem.footerItem.children[0]
            verify(add.visible)
            compare(add.height, bar.contentItem.height)
            mouseClick(add)
            compare(tabs.count, count + 1)
            bar.hideAdd = true
            compare(bar.contentItem.footerItem.width, 0)
            bar.hideAdd = false
        }

        function test_deleteKey() {
            const tab = findChild(bar, "tab:Tab 1")
            verify(tab !== null)
            const count = tabs.count
            tab.forceActiveFocus()
            keyClick(Qt.Key_Delete)
            compare(tabs.count, count - 1)
        }

        function test_lineTabsUnchanged() {
            verify(!lineTab.closable)
            verify(!findChild(lineTab, "tabCloseButton").visible)
            compare(lineBar.contentItem.footerItem.width, 0)
        }
    }
}
