// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Popover surface (spec section 16): popover background at
// elevation 3 (dark: extra #5e6064 border), 20px content padding, a 300 ms
// "bounce" scale-in and a fast fade-out. Modal popups dim the window with
// #111418 at 70%, like Blueprint overlays.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Popup {
    id: control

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
        NumberAnimation { property: "scale"; from: 0.3; to: 1; duration: 300; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.bounceCurve }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 100 }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 100 }
    }

    background: SurfaceBackground {
        color: Tokens.of(control.Blueprint.dark).popover
        dark: control.Blueprint.dark
        elevation: 3
        radius: Tokens.radius
        outerBorder: control.Blueprint.dark ? "#5e6064" : "transparent"
    }

    T.Overlay.modal: OverlayBackdrop { }
    T.Overlay.modeless: Rectangle { color: "transparent" }
}
