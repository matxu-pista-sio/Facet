// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Skeleton: a glowing placeholder shown while content loads.
//
//     Skeleton { width: 200; height: 14 }
//     Label { text: "Loading"; Skeleton { anchors.fill: parent; visible: busy } }
//
// Spec section 30.
import QtQuick
import Facet.Blueprint

Rectangle {
    id: root

    property bool running: visible

    implicitWidth: 100
    implicitHeight: 14
    radius: 2
    color: Tokens.alpha(Colors.lightGray1, 0.2)

    SequentialAnimation on color {
        running: root.running
        loops: Animation.Infinite
        ColorAnimation { from: Tokens.alpha(Colors.lightGray1, 0.2); to: Tokens.alpha(Colors.gray1, 0.2); duration: 1000 }
        ColorAnimation { from: Tokens.alpha(Colors.gray1, 0.2); to: Tokens.alpha(Colors.lightGray1, 0.2); duration: 1000 }
    }
}
