// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Blueprint Drawer (spec section 19): popover-colored panel without radius
// at elevation 4 (light) / 3 (dark), sliding in from its edge in 200 ms.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Drawer {
    id: control

    parent: T.Overlay.overlay

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // Popups attach to their window's Blueprint object, so a theme set on a
    // Page would not reach them. Follow the item the popup belongs to instead,
    // like Blueprint's `inheritDarkTheme` (a binding on the popup overrides it).
    Blueprint.theme: parent ? parent.Blueprint.theme : Blueprint.System

    padding: 20
    font.pixelSize: Tokens.fontSize

    enter: Transition {
        NumberAnimation { duration: Tokens.layoutTransitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
    }
    exit: Transition {
        NumberAnimation { duration: Tokens.layoutTransitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
    }

    background: SurfaceBackground {
        color: Tokens.of(control.Blueprint.dark).popover
        dark: control.Blueprint.dark
        elevation: control.Blueprint.dark ? 3 : 4
        radius: 0
    }

    T.Overlay.modal: OverlayBackdrop { }
    T.Overlay.modeless: Rectangle { color: "transparent" }
}
