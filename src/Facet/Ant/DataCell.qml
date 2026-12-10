// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Background of an antd Table cell (table/style/index.js, bordered.js,
// sorter.js): header cells are colorFillAlter over colorBgContainer with
// weight-600 text and a short 1px split line between columns; every cell has
// a 1px colorBorderSecondary line at the bottom; bordered tables add a line
// at the right of every cell plus the outer left and top edges, rounded at
// the header's outer corners (borderRadiusLG).
//
// Sorting: the sorted column's header is headerSortActiveBg
// (colorFillSecondary over the container) and its body cells bodySortBg
// (colorFillAlter over the container); a hovered sortable header is
// headerSortHoverBg (colorFillContent over the container). Both drop the
// header split line after them.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property bool header
    property int row
    property int column
    property int columns: 1
    property bool bordered
    // Body: the row is hovered. Header: the (sortable) header is hovered.
    property bool hovered
    property bool selected
    property bool striped
    // The cell belongs to the sorted column.
    property bool sortActive
    // The header split line after this cell (antd omits it after the
    // selection column).
    property bool split: true
    // Rounded outer header corners (square when a title sits above).
    property bool rounded: true

    readonly property bool __first: column === 0
    readonly property bool __last: column === columns - 1
    readonly property real __radius: header && rounded ? token.borderRadiusLG : 0
    readonly property color __lineColor: token.colorBorderSecondary

    // Background: header bg / selected / hovered / sorted / container.
    Rectangle {
        anchors.fill: parent
        topLeftRadius: root.header && root.__first ? root.__radius : 0
        topRightRadius: root.header && root.__last ? root.__radius : 0
        color: {
            const t = root.token
            if (root.header) {
                if (root.sortActive)
                    return Qt.tint(t.colorBgContainer, t.colorFillSecondary)
                if (root.hovered)
                    return Qt.tint(t.colorBgContainer, t.colorFillContent)
                return Qt.tint(t.colorBgContainer, t.colorFillAlter)
            }
            if (root.selected)
                return root.hovered ? t.controlItemBgActiveHover : t.controlItemBgActive
            if (root.hovered || root.sortActive)
                return Qt.tint(t.colorBgContainer, t.colorFillAlter)
            if (root.striped && root.row % 2 === 1)
                return Qt.tint(t.colorBgContainer, t.colorFillQuaternary)
            return t.colorBgContainer
        }
        Behavior on color {
            ColorAnimation { duration: root.token.motionDurationMid }
        }
    }

    // Bottom line on every cell.
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: root.token.lineWidth
        color: root.__lineColor
    }

    // Header split line between columns (not in bordered tables, and not
    // after a sorted or hovered sortable header).
    Rectangle {
        visible: root.header && !root.bordered && !root.__last && root.split
                 && !root.sortActive && !root.hovered
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: root.token.lineWidth
        height: Math.round(root.token.fontSize * 1.6)
        color: root.__lineColor
    }

    // Bordered: a line at the right of every cell.
    Rectangle {
        visible: root.bordered
        anchors.right: parent.right
        width: root.token.lineWidth
        height: parent.height
        color: root.__lineColor
    }

    // Bordered: the outer left edge (first column) and top edge (header).
    // An outline rectangle larger than the cell and clipped by it draws
    // the straight edges and, at the header's outer corners, the rounding.
    Item {
        visible: root.bordered && (root.__first || root.header)
        anchors.fill: parent
        clip: true
        Rectangle {
            readonly property real __grow: Math.max(root.__radius, 1) * 2 + 2
            x: root.__first ? 0 : -__grow
            y: root.header ? 0 : -__grow
            width: parent.width + (root.__first ? __grow : 2 * __grow)
                   + (root.header && root.__last ? -__grow : 0)
            height: parent.height + (root.header ? __grow : 2 * __grow)
            radius: root.header && (root.__first || root.__last) ? root.__radius : 0
            color: "transparent"
            border.width: root.token.lineWidth
            border.color: root.__lineColor
        }
    }
}
