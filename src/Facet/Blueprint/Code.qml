// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint inline code: monospace text in a small bordered box.
//
//     Row { Label { text: "Run " } Code { text: "cmake --build build" } }
//
// Spec section 4.
import QtQuick
import Facet.Blueprint

Label {
    id: control

    readonly property bool __dark: Blueprint.dark

    topPadding: 2
    bottomPadding: 2
    leftPadding: 4
    rightPadding: 4
    font.family: "monospace"
    font.pixelSize: Tokens.fontSizeSmall
    color: Tokens.of(__dark).textMuted

    background: Rectangle {
        radius: Tokens.radius
        color: control.__dark ? Tokens.alpha(Colors.black, 0.3) : Tokens.alpha(Colors.white, 0.7)
        border.width: 1
        border.color: control.__dark ? Tokens.alpha(Colors.white, 0.2) : Tokens.alpha(Colors.black, 0.2)
    }
}
