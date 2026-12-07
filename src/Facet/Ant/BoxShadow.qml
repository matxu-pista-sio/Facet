// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Draws an antd box-shadow token (Ant.token.boxShadow, boxShadowSecondary,
// boxShadowTertiary, boxShadowCard, ...) under a surface, layer by layer.
// Each layer is { x, y, blur, spread, color, inset }; inset layers are
// skipped (draw them on the surface itself if needed). Place it behind the
// surface and give it the surface's geometry and radius:
//
//     Item {
//         BoxShadow { anchors.fill: parent; layers: control.Ant.token.boxShadowSecondary; radius: 8 }
//         Rectangle { anchors.fill: parent; radius: 8; color: control.Ant.token.colorBgElevated }
//     }
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects

Item {
    id: root

    property var layers: []
    property real radius: 0

    Repeater {
        model: root.layers
        // RectangularShadow mirrors CSS box-shadow: blur is the CSS blur radius.
        RectangularShadow {
            required property var modelData
            visible: !modelData.inset
            x: modelData.x - modelData.spread
            y: modelData.y - modelData.spread
            width: root.width + 2 * modelData.spread
            height: root.height + 2 * modelData.spread
            blur: modelData.blur
            radius: Math.max(0, root.radius + modelData.spread)
            color: modelData.color
        }
    }
}
