// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Cascader: choosing a path with the mouse and the keyboard, changeOnSelect,
// hover expansion, search and clear.
import QtQuick
import QtTest
import Facet.Ant

Item {
    id: root
    width: 800
    height: 600

    readonly property var residences: [
        { value: "zhejiang", label: "Zhejiang", children: [
            { value: "hangzhou", label: "Hangzhou", children: [
                { value: "xihu", label: "West Lake" },
                { value: "xiasha", label: "Xia Sha", disabled: true } ] } ] },
        { value: "jiangsu", label: "Jiangsu", children: [
            { value: "nanjing", label: "Nanjing", children: [ { value: "zhonghuamen", label: "Zhong Hua Men" } ] } ] },
        { value: "off", label: "Disabled", disabled: true }
    ]

    Component {
        id: cascaderComponent
        Cascader {
            x: 20
            y: 20
            options: root.residences
        }
    }

    SignalSpy { id: changedSpy; signalName: "changed" }

    TestCase {
        name: "Cascader"
        when: windowShown

        function createCascader(props) {
            const c = createTemporaryObject(cascaderComponent, root, props || {})
            verify(c)
            changedSpy.clear()
            changedSpy.target = c
            return c
        }

        // The open columns (CascaderColumn items) left to right.
        function columns(c) {
            const row = c.popup.contentItem.children[0]
            const out = []
            for (let i = 0; i < row.children.length; ++i) {
                if (row.children[i].items !== undefined)
                    out.push(row.children[i])
            }
            out.sort((a, b) => a.x - b.x)
            return out
        }

        function clickItem(c, column, index) {
            const cols = columns(c)
            const col = cols[column]
            mouseClick(col, 30, 4 + index * 32 + 16)
        }

        function test_mousePath() {
            const c = createCascader()
            compare(c.implicitWidth, 184)
            mouseClick(c, 30, c.height / 2)
            tryCompare(c.popup, "opened", true)
            compare(columns(c).length, 1)
            clickItem(c, 0, 0)
            compare(columns(c).length, 2)
            compare(changedSpy.count, 0)
            clickItem(c, 1, 0)
            compare(columns(c).length, 3)
            clickItem(c, 2, 1)                 // disabled: nothing happens
            compare(changedSpy.count, 0)
            clickItem(c, 2, 0)
            compare(c.value, ["zhejiang", "hangzhou", "xihu"])
            compare(changedSpy.count, 1)
            compare(changedSpy.signalArguments[0][1].map(o => o.label), ["Zhejiang", "Hangzhou", "West Lake"])
            compare(c.__displayText, "Zhejiang / Hangzhou / West Lake")
            tryCompare(c.popup, "visible", false)
            // Reopening shows the chosen path.
            mouseClick(c, 30, c.height / 2)
            tryCompare(c.popup, "opened", true)
            compare(columns(c).length, 3)
            compare(columns(c)[2].activeIndex, 0)
        }

        function test_changeOnSelect() {
            const c = createCascader({ changeOnSelect: true })
            mouseClick(c, 30, c.height / 2)
            tryCompare(c.popup, "opened", true)
            clickItem(c, 0, 1)
            compare(c.value, ["jiangsu"])
            verify(c.popup.visible)
        }

        function test_hoverExpands() {
            const c = createCascader({ expandTrigger: "hover" })
            mouseClick(c, 30, c.height / 2)
            tryCompare(c.popup, "opened", true)
            const col = columns(c)[0]
            mouseMove(col, 30, 4 + 32 + 16)
            tryCompare(c, "__activePath", ["jiangsu"])
            compare(columns(c).length, 2)
            compare(changedSpy.count, 0)
        }

        function test_keyboard() {
            const c = createCascader()
            c.forceActiveFocus()
            keyClick(Qt.Key_Down)
            tryCompare(c.popup, "visible", true)
            keyClick(Qt.Key_Down)
            compare(c.__activePath, ["zhejiang"])
            keyClick(Qt.Key_Down)
            compare(c.__activePath, ["jiangsu"])
            keyClick(Qt.Key_Down)                // skips the disabled one, wraps
            compare(c.__activePath, ["zhejiang"])
            keyClick(Qt.Key_Right)
            compare(c.__activePath, ["zhejiang", "hangzhou"])
            keyClick(Qt.Key_Left)
            compare(c.__activePath, ["zhejiang"])
            keyClick(Qt.Key_Return)              // opens the next column
            keyClick(Qt.Key_Return)
            compare(c.__activePath, ["zhejiang", "hangzhou", "xihu"])
            keyClick(Qt.Key_Return)              // a leaf: chosen
            compare(c.value, ["zhejiang", "hangzhou", "xihu"])
            tryCompare(c.popup, "visible", false)
        }

        function test_search() {
            const c = createCascader({ showSearch: true })
            mouseClick(c, 30, c.height / 2)
            keyClick(Qt.Key_M)
            keyClick(Qt.Key_E)
            compare(c.searchValue, "me")
            compare(c.__results.length, 1)
            compare(c.__resultRows[0].label, "Jiangsu / Nanjing / Zhong Hua Men")
            verify(c.__resultRows[0].highlight.indexOf("<font") > 0)
            keyClick(Qt.Key_Return)
            compare(c.value, ["jiangsu", "nanjing", "zhonghuamen"])
            compare(c.searchValue, "")
        }

        function test_displayRenderAndClear() {
            const c = createCascader({ value: ["zhejiang", "hangzhou"], displayRender: labels => labels[labels.length - 1] })
            compare(c.__displayText, "Hangzhou")
            mouseMove(c, 30, c.height / 2)
            tryCompare(c, "__clearVisible", true)
            wait(250)
            mouseClick(c, c.width - 12 - 6, c.height / 2)
            compare(c.value, [])
            compare(changedSpy.count, 1)
        }
    }
}
