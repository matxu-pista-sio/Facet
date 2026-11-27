// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// The application name in a Navbar: 16px text with 16px space after it.
//
//     NavbarHeading { text: "Blueprint" }
//
// Spec section 22.
import QtQuick
import Facet.Blueprint

Label {
    rightPadding: 16
    font.pixelSize: Tokens.fontSizeLarge
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
}
