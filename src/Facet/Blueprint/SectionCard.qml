// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// A padded block inside a Section. Consecutive cards are separated by a 1px line.
//
//     Section { title: "Details"; SectionCard { Label { text: "Content" } } }
//
// Spec section 26.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Pane {
    id: control

    property bool compact
    // false removes the padding, e.g. for an edge-to-edge table.
    property bool padded: true

    width: parent ? parent.width : implicitWidth
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)
    padding: !padded ? 0 : compact ? 16 : 20
    font.pixelSize: Tokens.fontSize

    background: Item {
        Rectangle {
            visible: control.Positioner.index > 0
            width: parent.width
            height: 1
            color: Tokens.of(control.Blueprint.dark).divider
        }
    }
}
