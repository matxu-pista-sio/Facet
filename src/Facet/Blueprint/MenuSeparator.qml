// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Blueprint menu divider: a full-bleed 1px line with 4px above and below.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.MenuSeparator {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // Bleed through the menu's 4px padding, like Blueprint's `margin: 4px -4px`.
    leftPadding: -4
    rightPadding: -4
    topPadding: 4
    bottomPadding: 4

    contentItem: Rectangle {
        implicitWidth: 172
        implicitHeight: 1
        color: Tokens.of(control.Blueprint.dark).divider
    }
}
