// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// A 20px vertical line between Navbar items, with 8px margins.
//
//     NavbarDivider { }
//
// Spec section 22.
import QtQuick
import Facet.Blueprint

Item {
    id: root

    implicitWidth: 17
    implicitHeight: 20
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined

    Rectangle {
        x: 8
        width: 1
        height: parent.height
        color: Tokens.of(root.Blueprint.dark).divider
    }
}
