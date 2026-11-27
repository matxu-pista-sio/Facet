// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// ToolBar drawn as a Blueprint Navbar (spec section 22): 50px high, 16px
// side padding, surface color at elevation 1. Put ToolButtons, Labels and
// ToolSeparators in a RowLayout inside it.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.ToolBar {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: 16
    rightPadding: 16
    font.pixelSize: Tokens.fontSize

    background: SurfaceBackground {
        implicitHeight: 50
        color: Tokens.of(control.Blueprint.dark).surface
        dark: control.Blueprint.dark
        elevation: 1
        radius: 0
    }
}
