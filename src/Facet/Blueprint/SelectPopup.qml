// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The popover of Select, Suggest and MultiSelect: Blueprint's "minimal"
// popover (spec sections 16 and 39). Popover surface at elevation 3, flush
// below its parent (bottom-start), above it when there is more room there,
// fading in and out over 100 ms. Like the other Facet popups it follows the
// theme of the item it belongs to.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Popup {
    id: control

    // Opens above the parent: set by reposition() when it opens.
    property bool flipped
    // Align the right edges (right-to-left layouts).
    property bool alignRight

    function reposition() {
        const target = parent
        const win = target ? target.Window.window : null
        if (!win) {
            flipped = false
            return
        }
        const p = target.mapToItem(null, 0, 0)
        const below = win.height - (p.y + target.height) - bottomMargin
        const above = p.y - topMargin
        flipped = implicitHeight > below && above > below
    }

    Blueprint.theme: parent ? parent.Blueprint.theme : Blueprint.System

    x: alignRight && parent ? parent.width - width : 0
    y: flipped ? -height : (parent ? parent.height : 0)
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)
    margins: 4
    padding: 4
    font.pixelSize: Tokens.fontSize
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent

    onAboutToShow: reposition()
    onImplicitHeightChanged: {
        if (visible)
            reposition()
    }

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Tokens.transitionDuration }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Tokens.transitionDuration }
    }

    background: SurfaceBackground {
        color: Tokens.of(control.Blueprint.dark).popover
        dark: control.Blueprint.dark
        elevation: 3
        radius: Tokens.radius
        outerBorder: control.Blueprint.dark ? "#5e6064" : "transparent"
    }
}
