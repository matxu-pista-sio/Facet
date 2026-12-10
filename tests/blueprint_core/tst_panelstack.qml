// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// PanelStack: initial panel, push / pop with signals, the back button, and
// the panelStack property handed to panels.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Blueprint

Item {
    id: root
    width: 600
    height: 400

    Component {
        id: rootPanel
        Item {
            property PanelStack panelStack
            objectName: "root"
        }
    }
    Component {
        id: childPanel
        Item {
            property string label
            objectName: "child"
        }
    }
    Component {
        id: stackComponent
        PanelStack {
            width: 320
            height: 240
            initialPanel: rootPanel
            initialTitle: "Settings"
        }
    }
    Component {
        id: spyComponent
        SignalSpy { }
    }

    TestCase {
        name: "PanelStack"
        when: windowShown

        function test_initialPanel() {
            const stack = createTemporaryObject(stackComponent, root)
            compare(stack.depth, 1)
            verify(stack.currentPanel)
            compare(stack.currentPanel.objectName, "root")
            compare(stack.currentPanel.panelStack, stack, "panels that ask for it get the stack")
        }

        function test_pushPop() {
            const stack = createTemporaryObject(stackComponent, root)
            const opened = createTemporaryObject(spyComponent, root, { target: stack, signalName: "opened" })
            const closed = createTemporaryObject(spyComponent, root, { target: stack, signalName: "closed" })
            const panel = stack.push(childPanel, { label: "Wi-Fi" }, "Network")
            verify(panel)
            compare(panel.label, "Wi-Fi")
            compare(stack.depth, 2)
            compare(opened.count, 1)
            compare(opened.signalArguments[0][0], panel)
            tryCompare(stack, "currentPanel", panel)
            stack.pop()
            compare(closed.count, 1)
            compare(closed.signalArguments[0][0], panel)
            tryCompare(stack, "depth", 1)
            // The initial panel stays.
            stack.pop()
            compare(stack.depth, 1)
            compare(closed.count, 1)
        }

        function test_backButton() {
            const stack = createTemporaryObject(stackComponent, root)
            stack.push(childPanel, { }, "Network", StackView.Immediate)
            compare(stack.depth, 2)
            // The back button sits 4px from the start of the 30px header.
            mouseClick(stack, 20, 15)
            tryCompare(stack, "depth", 1)
        }

        function test_panelFillsBody() {
            const stack = createTemporaryObject(stackComponent, root)
            const panel = stack.push(childPanel, { }, "Network", StackView.Immediate)
            compare(panel.width, 320)
            // Below the 30px header.
            compare(panel.height, 240 - 30)
        }
    }
}
