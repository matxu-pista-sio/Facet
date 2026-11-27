// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Background of Blueprint buttons: fill, inset 1px ring and drop shadow for
// solid buttons, a real 1px border for outlined ones, nothing for minimal.
// Spec section 3.
import QtQuick
import QtQuick.Effects
import Facet.Blueprint

Item {
    id: root

    property var colors: ({ background: "transparent", text: "black", icon: "black", border: "transparent" })
    property bool dark
    property int intent: Blueprint.NoIntent
    property int variant: Blueprint.Solid
    property string state_: "rest"
    property bool focusVisible
    property real radius: Tokens.radius
    // Per-corner radii, used by ButtonStrip to square inner corners.
    property real topLeftRadius: radius
    property real topRightRadius: radius
    property real bottomLeftRadius: radius
    property real bottomRightRadius: radius

    readonly property bool solid: variant === Blueprint.Solid
    readonly property bool enabledState: state_ !== "disabled"

    RectangularShadow {
        visible: root.solid && root.enabledState
        anchors.fill: parent
        offset.y: 1
        blur: 2
        radius: root.radius
        color: {
            const strong = root.state_ === "pressed" || root.state_ === "hover"
            if (!root.dark)
                return Qt.rgba(17 / 255, 20 / 255, 24 / 255, strong ? 0.2 : 0.1)
            if (root.state_ === "pressed" || (root.state_ === "hover" && root.intent === Blueprint.NoIntent))
                return Qt.rgba(17 / 255, 20 / 255, 24 / 255, 0.4)
            return Qt.rgba(17 / 255, 20 / 255, 24 / 255, 0.2)
        }
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: root.topLeftRadius
        topRightRadius: root.topRightRadius
        bottomLeftRadius: root.bottomLeftRadius
        bottomRightRadius: root.bottomRightRadius
        color: root.colors.background
        border.width: root.variant === Blueprint.Outlined || (root.solid && root.enabledState) ? 1 : 0
        border.color: root.variant === Blueprint.Outlined ? root.colors.border
                    : root.dark ? Qt.rgba(1, 1, 1, 0.1)
                    : Qt.rgba(69 / 255, 78 / 255, 91 / 255, 0.325)
    }

    FocusRing {
        visible: root.focusVisible
        targetRadius: root.radius
        border.color: Tokens.of(root.dark).focus
    }
}
