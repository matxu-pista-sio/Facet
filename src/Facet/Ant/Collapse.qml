// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Collapse: a stack of CollapsePanels whose bodies open and close.
//
//     Collapse {
//         CollapsePanel { title: "This is panel header 1"; expanded: true
//             Label { text: "A dog is a type of domesticated animal." } }
//         CollapsePanel { title: "This is panel header 2"; Label { text: "..." } }
//         CollapsePanel { title: "Disabled"; collapsible: "disabled" }
//     }
//     Collapse { accordion: true; bordered: false; ... }   // one open panel; borderless
//     Collapse { ghost: true; ... }                        // no background or borders
//     Collapse { expandIconPosition: "end"; Ant.size: Ant.Small; ... }
//
// Sizes follow Ant.size: Small (8px headers), Middle (default) and Large.
import QtQuick
import Facet.Ant

Item {
    id: root

    property bool accordion: false
    property bool bordered: true
    property bool ghost: false
    // "start" (default) or "end": which side of the header the arrow is on.
    property string expandIconPosition: "start"
    default property alias panels: column.data

    // Emitted when a panel opens or closes.
    signal changed(CollapsePanel panel, bool expanded)

    readonly property bool __isAntCollapse: true
    readonly property AntToken __t: Ant.token
    readonly property real __radius: __t.borderRadiusLG
    readonly property bool __framed: bordered && !ghost

    implicitWidth: Math.max(240, column.implicitWidth)
    implicitHeight: column.implicitHeight + (__framed ? 2 * __t.lineWidth : 0)

    // Called by a panel when it opens or closes.
    function __panelToggled(panel: CollapsePanel, expanded: bool) {
        if (expanded && root.accordion) {
            for (const child of column.children) {
                if (child !== panel && child instanceof CollapsePanel)
                    child.expanded = false
            }
        }
        root.changed(panel, expanded)
    }

    // headerBg (colorFillAlter) under the headers, with the colorBorder frame.
    Rectangle {
        anchors.fill: parent
        radius: root.ghost ? 0 : root.__radius
        color: root.ghost ? "transparent" : root.__t.colorFillAlter
        border.width: root.__framed ? root.__t.lineWidth : 0
        border.color: root.__t.colorBorder
    }

    Column {
        id: column
        x: root.__framed ? root.__t.lineWidth : 0
        y: x
        width: parent.width - 2 * x
    }
}
