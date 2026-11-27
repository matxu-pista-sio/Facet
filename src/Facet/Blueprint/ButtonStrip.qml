// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// ButtonStrip is Blueprint's ButtonGroup: buttons joined into one control.
// (QtQuick.Controls already has a non-visual ButtonGroup, hence the name.)
//
//     ButtonStrip {
//         Button { icon.name: "align-left"; text: "Left" }
//         Button { icon.name: "align-center"; text: "Center"; checked: true }
//         Button { icon.name: "align-right"; text: "Right" }
//     }
//     ButtonStrip { Blueprint.variant: Blueprint.Minimal; Button { icon.name: "edit" } Button { icon.name: "trash" } }
//     ButtonStrip { vertical: true; fill: true; ... }
//
// Blueprint.variant and Blueprint.size set on the strip apply to every button.
// Solid and outlined buttons overlap by 1px and only the outer corners are
// rounded; minimal buttons keep their own corners. Spec section 3.
import QtQuick
import QtQuick.Layouts
import Facet.Blueprint

Item {
    id: root

    property bool vertical
    // Stretch the buttons to fill the strip's width (or height when vertical).
    property bool fill
    default property alias buttons: layout.data

    readonly property bool __joined: Blueprint.variant !== Blueprint.Minimal
    property var __watched: []

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight

    GridLayout {
        id: layout
        anchors.fill: parent
        flow: root.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
        columnSpacing: root.__joined ? -1 : 0
        rowSpacing: root.__joined ? -1 : 0
        onChildrenChanged: Qt.callLater(root.__update)
        onColumnSpacingChanged: root.__update()
    }

    onVerticalChanged: __update()
    onFillChanged: __update()
    Component.onCompleted: __update()

    function __update() {
        const items = []
        for (const child of layout.children) {
            if (root.__watched.indexOf(child) < 0) {
                root.__watched.push(child)
                child.visibleChanged.connect(root.__update)
            }
            if (child.visible)
                items.push(child)
        }
        for (let i = 0; i < items.length; ++i) {
            const c = items[i]
            if (root.vertical)
                c.Layout.fillWidth = true
            else
                c.Layout.fillWidth = root.fill
            if (root.vertical && root.fill)
                c.Layout.fillHeight = true

            // Keep the hovered / pressed button's border on top (Blueprint z-index).
            if (c.down !== undefined) {
                c.z = Qt.binding(() => (c.Blueprint.intent !== Blueprint.NoIntent ? 5 : 0)
                                     + (!c.enabled ? 3 : (c.down || c.checked) ? 7 : c.hovered ? 6 : c.visualFocus ? 5 : 4))
            }

            const bg = c.background
            if (!bg || bg.topLeftRadius === undefined)
                continue
            const r = Tokens.radius
            const first = i === 0
            const last = i === items.length - 1
            if (!root.__joined) {
                bg.topLeftRadius = bg.topRightRadius = bg.bottomLeftRadius = bg.bottomRightRadius = r
            } else if (root.vertical) {
                bg.topLeftRadius = bg.topRightRadius = first ? r : 0
                bg.bottomLeftRadius = bg.bottomRightRadius = last ? r : 0
            } else {
                bg.topLeftRadius = bg.bottomLeftRadius = first ? r : 0
                bg.topRightRadius = bg.bottomRightRadius = last ? r : 0
            }
        }
    }
}
