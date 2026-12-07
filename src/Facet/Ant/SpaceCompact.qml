// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Space.Compact: joins buttons, inputs and selects into one control.
//
//     SpaceCompact {
//         TextField { text: "0571" ; Layout.preferredWidth: 80 }
//         TextField { text: "26888888"; Layout.fillWidth: true }
//     }
//     SpaceCompact {
//         Input { placeholderText: "Search" }
//         Button { text: "Submit"; Ant.type: Ant.Primary }
//     }
//     SpaceCompact { vertical: true; Button { text: "A" } Button { text: "B" } }
//
// Like antd (style/compact-item.js): items overlap by one border width,
// only the outer corners stay rounded, and the hovered (z 4) or focused
// (z 3) item is drawn on top so its border wins. `block` stretches the items
// over the full width. Set Ant.size on the SpaceCompact to size every item.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Facet.Ant

GridLayout {
    id: root

    property bool vertical
    property bool block

    readonly property list<Item> __items: children.filter(item => item.visible)

    flow: vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
    rows: vertical ? -1 : 1
    columns: vertical ? 1 : -1
    rowSpacing: -Ant.token.lineWidth
    columnSpacing: -Ant.token.lineWidth

    // One set of bindings per item: squared inner corners, z order, block width.
    Instantiator {
        model: root.__items
        delegate: QtObject {
            id: joint

            required property Item modelData
            required property int index

            readonly property bool first: index === 0
            readonly property bool last: index === root.__items.length - 1
            // Controls and text fields expose their background; ButtonBackground and
            // InputBackground have per-corner radii.
            readonly property Item background: (joint.modelData as T.Control)?.background
                                               ?? (joint.modelData as T.TextField)?.background
                                               ?? (joint.modelData as T.TextArea)?.background
                                               ?? null
            readonly property bool joinable: background !== null && "topLeftRadius" in background
            readonly property bool hovered: (joint.modelData as T.Control)?.hovered
                                            || (joint.modelData as T.TextField)?.hovered
                                            || false

            // Horizontal: square the start corners of all but the first item and
            // the end corners of all but the last; vertical: top and bottom.
            readonly property list<Binding> bindings: [
                Binding {
                    when: joint.joinable && !joint.first
                    target: joint.background
                    property: "topLeftRadius"
                    value: 0
                },
                Binding {
                    when: joint.joinable && (root.vertical ? !joint.first : !joint.last)
                    target: joint.background
                    property: "topRightRadius"
                    value: 0
                },
                Binding {
                    when: joint.joinable && (root.vertical ? !joint.last : !joint.first)
                    target: joint.background
                    property: "bottomLeftRadius"
                    value: 0
                },
                Binding {
                    when: joint.joinable && !joint.last
                    target: joint.background
                    property: "bottomRightRadius"
                    value: 0
                },
                Binding {
                    target: joint.modelData
                    property: "z"
                    value: !joint.modelData.enabled ? 0
                         : joint.hovered ? 4
                         : joint.modelData.activeFocus ? 3 : 2
                },
                Binding {
                    when: root.block
                    target: joint.modelData.Layout
                    property: "fillWidth"
                    value: true
                }
            ]
        }
    }
}
