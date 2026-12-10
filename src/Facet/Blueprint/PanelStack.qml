// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint PanelStack (PanelStack2): panels stacked on top of each other,
// each with a 30px header showing its title and a back button to the
// previous panel; panels slide in and out like Blueprint's (spec section 40).
//
//     PanelStack {
//         id: panels
//         width: 320
//         height: 240
//         initialPanel: settingsPanel
//         initialTitle: "Settings"
//     }
//     Component {
//         id: settingsPanel
//         Item {
//             Button { text: "Network"; onClicked: panels.push(networkPanel, { }, "Network") }
//         }
//     }
//
// push(component, properties, title) opens a panel on top and pop() closes
// it (the back button pops too); opened(panel) and closed(panel) report
// them. push() takes an optional fourth argument, a StackView operation
// such as StackView.Immediate. A panel that declares
// `property PanelStack panelStack` gets the stack. showPanelHeader: false
// hides the headers. It uses this style's StackView, so it moves like
// Blueprint's PanelStack.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Control {
    id: control

    property Component initialPanel: null
    property string initialTitle
    property var initialProperties: ({})
    property bool showPanelHeader: true

    readonly property int depth: stack.depth
    readonly property Item currentPanel: (stack.currentItem as PanelStackView)?.panel ?? null

    signal opened(Item panel)
    signal closed(Item panel)

    // Opens a panel on top of the stack. `operation` is an optional
    // StackView operation (StackView.Immediate skips the animation).
    function push(component, properties, title, operation) {
        const below = stack.currentItem as PanelStackView
        const view = stack.push(viewComponent, {
            stack: control,
            title: title ?? "",
            previousTitle: below ? below.title : "",
            canGoBack: stack.depth > 0,
            panelComponent: component,
            panelProperties: properties ?? {}
        }, operation ?? T.StackView.PushTransition) as PanelStackView
        if (view)
            control.opened(view.panel)
        return view ? view.panel : null
    }

    // Closes the top panel (the initial panel stays).
    function pop() {
        if (stack.depth <= 1)
            return
        const view = stack.currentItem as PanelStackView
        if (view)
            control.closed(view.panel)
        stack.pop()
    }

    implicitWidth: 300
    implicitHeight: 200
    padding: 0
    font.pixelSize: Tokens.fontSize

    Component {
        id: viewComponent
        PanelStackView {
            showHeader: control.showPanelHeader
            onBackRequested: control.pop()
        }
    }

    contentItem: StackView {
        id: stack
        clip: true
    }

    Component.onCompleted: {
        if (initialPanel) {
            stack.push(viewComponent, {
                stack: control,
                title: initialTitle,
                canGoBack: false,
                panelComponent: initialPanel,
                panelProperties: initialProperties
            }, T.StackView.Immediate)
        }
    }
}
