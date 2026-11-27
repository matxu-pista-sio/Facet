// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Menu inside a popover (spec sections 15 and 16): 4px padding,
// min-width 180, popover background and elevation 3. Menus fade in like
// Blueprint's "minimal" popovers, which dropdowns use.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Menu {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // Popups attach to their window's Blueprint object, so a theme set on a
    // Page would not reach them. Follow the item the popup belongs to instead,
    // like Blueprint's `inheritDarkTheme` (a binding on the popup overrides it).
    Blueprint.theme: parent ? parent.Blueprint.theme : Blueprint.System

    margins: 0
    padding: 4
    overlap: 4
    font.pixelSize: Tokens.fontSizeFor(Blueprint.size)

    delegate: MenuItem { }

    contentItem: ListView {
        implicitHeight: contentHeight
        model: control.contentModel
        interactive: Window.window
                     ? contentHeight + control.topPadding + control.bottomPadding > control.height
                     : false
        // Only clip while scrolling, so separators can bleed into the padding.
        clip: interactive
        currentIndex: control.currentIndex
        ScrollIndicator.vertical: ScrollIndicator { }
    }

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Tokens.transitionDuration }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Tokens.transitionDuration }
    }

    background: SurfaceBackground {
        implicitWidth: 180
        implicitHeight: 38
        color: Tokens.of(control.Blueprint.dark).popover
        dark: control.Blueprint.dark
        elevation: 3
        radius: Tokens.radius
        outerBorder: control.Blueprint.dark ? "#5e6064" : "transparent"
    }

    T.Overlay.modal: OverlayBackdrop { }
    T.Overlay.modeless: Rectangle { color: "transparent" }
}
