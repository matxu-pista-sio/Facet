// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// The semantic colors of one Blueprint theme. Tokens.light and Tokens.dark are
// the two instances; get the one for an item with `Tokens.of(item.Blueprint.dark)`.
// Values come from docs/blueprint-spec.md (computed from Blueprint 6 CSS).
import QtQuick

QtObject {
    required property bool dark

    // Text
    property color text
    property color textMuted
    property color textDisabled
    property color link
    property color icon            // icons inside controls (muted)

    // Surfaces
    property color appBackground
    property color surface         // Card, Navbar, Menu bar, Pane
    property color popover         // Popover, Menu
    property color dialog          // Dialog body
    property color dialogHeader
    property color tooltip
    property color tooltipText

    // Lines
    property color divider         // separators, dialog header line
    property color border          // subtle surface border
    property color borderStrong

    // Focus outline (2px, offset 2px, keyboard focus only)
    property color focus

    // Text inputs
    property color inputBackground
    property color inputDisabledBackground
    property color inputRing        // inset 1px ring at rest
    property color inputShade       // the 1px inner shade (top in light, bottom in dark)

    // Tracks (ProgressBar, Slider, Spinner)
    property color track
    property color meter           // default (no intent) fill

    // Hover / pressed overlays for list-like rows (menu items, tree nodes)
    property color rowHover
    property color rowPressed
}
