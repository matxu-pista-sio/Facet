// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Background of Blueprint cards (Card and the control cards). On its own: the
// surface at its elevation, raised to 3 on hover and dropped to 1 while
// pressed when interactive, with the selected rings (spec section 14). In a
// CardList: a flat row with hover / selected fills and a muted 1px divider
// under every row but the last (spec section 40).
import QtQuick
import Facet.Blueprint

Item {
    id: root

    property bool dark
    property int elevation
    property bool interactive
    property bool hovered
    property bool pressed
    property bool selected
    // Set when the card is a row of a CardList.
    property CardList list: null
    property bool first
    property bool last

    readonly property bool inList: list !== null
    readonly property ThemeTokens __t: Tokens.of(dark)
    readonly property real __topRadius: inList && list.bordered && first ? Tokens.radius : 0
    readonly property real __bottomRadius: inList && list.bordered && last ? Tokens.radius : 0

    // --- On its own -------------------------------------------------------
    // Selected: 3px soft ring plus a 1px solid ring.
    Rectangle {
        visible: !root.inList && root.selected
        anchors.fill: parent
        anchors.margins: -3
        radius: Tokens.radius + 3
        color: root.dark ? Tokens.alpha("#8cbbff", 0.4) : Tokens.alpha(Colors.blue4, 0.2)
    }
    SurfaceBackground {
        visible: !root.inList
        anchors.fill: parent
        dark: root.dark
        color: root.__t.surface
        radius: Tokens.radius
        elevation: !root.interactive ? root.elevation
                 : root.pressed ? 1
                 : root.hovered ? 3 : root.elevation
    }
    Rectangle {
        visible: !root.inList && root.selected
        anchors.fill: parent
        anchors.margins: -1
        radius: Tokens.radius + 1
        color: "transparent"
        border.width: 1
        border.color: root.dark ? "#8cbbff" : Colors.blue4
    }

    // --- In a CardList ----------------------------------------------------
    Rectangle {
        visible: root.inList
        anchors.fill: parent
        topLeftRadius: root.__topRadius
        topRightRadius: root.__topRadius
        bottomLeftRadius: root.__bottomRadius
        bottomRightRadius: root.__bottomRadius
        color: root.selected ? (root.dark ? Colors.darkGray4 : Colors.lightGray4)
             : root.interactive && (root.hovered || root.pressed) ? (root.dark ? Colors.darkGray3 : Colors.lightGray5)
             : root.__t.surface
    }
    // Blueprint 6 asks for --bp-divider-color-muted, which its CSS never
    // defines, so its rows lose the line; this draws the intended muted
    // divider (--bp-surface-divider-color-muted).
    Rectangle {
        visible: root.inList && !root.last
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: root.dark ? Qt.rgba(1, 1, 1, 0.1) : Tokens.alpha(Colors.black, 0.1)
    }
}
