// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Card: a bounded surface for grouping related content.
//
//     Card {
//         elevation: 1
//         ColumnLayout { Heading { level: 5; text: "Title" } Label { text: "Body" } }
//     }
//     Card { interactive: true; onClicked: open(); Label { text: "Clickable" } }
//     Card { selected: true; compact: true; Label { text: "Selected" } }
//
// elevation goes from 0 to 4. An interactive card rises to elevation 3 on
// hover and drops to 1 while pressed. Spec section 14.
//
// Inside a CardList a card becomes a flat row: at least 47px high with its
// content centered, 8px 20px padding (16px when the list is compact), and
// hover / selected fills instead of shadows (spec section 40).
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Frame {
    id: control

    property int elevation: 0
    property bool interactive
    property bool selected
    property bool compact
    readonly property bool pressed: tap.pressed
    signal clicked()

    // Set by CardList.
    property CardList __list: null
    readonly property bool __inList: __list !== null
    readonly property bool __dark: Blueprint.dark

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)

    padding: compact ? 16 : 20
    // CardList rows: 8px vertical padding, content centered in a 47px minimum.
    topPadding: __inList ? Math.max(8, (47 - contentHeight) / 2) : padding
    bottomPadding: topPadding
    leftPadding: __inList ? (__list.compact ? 16 : 20) : padding
    rightPadding: leftPadding
    hoverEnabled: interactive
    font.pixelSize: Tokens.fontSize

    background: CardBackground {
        dark: control.__dark
        elevation: control.elevation
        interactive: control.interactive
        hovered: control.hovered
        pressed: control.pressed
        selected: control.selected
        list: control.__list
        first: control.Positioner.isFirstItem
        last: control.Positioner.isLastItem

        TapHandler {
            id: tap
            enabled: control.interactive
            onTapped: control.clicked()
        }
        HoverHandler {
            enabled: control.interactive
            cursorShape: Qt.PointingHandCursor
        }
    }
}
