// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint heading (H1 to H6).
//
//     Heading { level: 1; text: "Dashboard" }
//     Heading { level: 5; text: "Card title" }
//
// Sizes 36/28/22/18/16/14 px, weight 600. Spec section 1.
import QtQuick
import Facet.Blueprint

Label {
    id: control

    property int level: 1

    readonly property var __sizes: [36, 28, 22, 18, 16, 14]
    readonly property var __lineHeights: [40, 32, 25, 21, 19, 16]
    readonly property int __index: Math.max(1, Math.min(6, level)) - 1

    font.pixelSize: __sizes[__index]
    font.weight: Font.DemiBold
    lineHeightMode: Text.FixedHeight
    lineHeight: __lineHeights[__index]
    Accessible.role: Accessible.Heading
}
