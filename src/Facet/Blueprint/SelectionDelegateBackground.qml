// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Row background of the check/radio/switch delegates, matching Blueprint
// menu items (spec section 15): hover and pressed tints, an "active" tint
// for highlighted rows, and the keyboard focus outline.
import QtQuick
import Facet.Blueprint

Rectangle {
    id: root

    property bool dark
    property bool hovered
    property bool pressed
    property bool highlighted
    property bool disabled
    property bool focusVisible

    implicitWidth: 180
    implicitHeight: 30
    radius: Tokens.radius
    color: {
        if (root.disabled)
            return "transparent"
        if (root.highlighted)
            return Tokens.alpha(Colors.blue3, root.dark ? 0.2 : 0.1)
        if (root.pressed)
            return Tokens.of(root.dark).rowPressed
        if (root.hovered)
            return Tokens.of(root.dark).rowHover
        return "transparent"
    }

    FocusRing {
        visible: root.focusVisible
        offset: -2
        targetRadius: root.radius
        border.color: Tokens.of(root.dark).focus
    }
}
