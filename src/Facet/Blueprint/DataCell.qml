// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Background of a Blueprint HTMLTable cell (spec section 31): a 1px separator
// above every body cell, an optional 1px line left of non-first columns,
// striped rows and the interactive row hover.
import QtQuick
import Facet.Blueprint

Item {
    id: root

    property bool dark
    property bool header
    property int row
    property int column
    property bool bordered
    property bool striped
    property bool rowHovered
    property bool selected

    readonly property ThemeTokens __t: Tokens.of(dark)

    Rectangle {
        anchors.fill: parent
        color: {
            if (root.selected)
                return Tokens.alpha(Colors.blue3, root.dark ? 0.2 : 0.1)
            if (root.header)
                return "transparent"
            if (root.rowHovered)
                return Tokens.alpha(root.dark ? Colors.gray1 : Colors.gray3, 0.3)
            if (root.striped && root.row % 2 === 0)
                return Tokens.alpha(root.dark ? Colors.gray1 : Colors.gray3, 0.15)
            return "transparent"
        }
    }
    // Row separator (inset 0 1px 0 0): on top of every body cell.
    Rectangle {
        visible: !root.header
        width: parent.width
        height: 1
        color: root.__t.divider
    }
    // Column separator (inset 1px 0 0 0): bordered tables, non-first cells.
    Rectangle {
        visible: root.bordered && root.column > 0
        width: 1
        height: parent.height
        color: root.__t.divider
    }
}
