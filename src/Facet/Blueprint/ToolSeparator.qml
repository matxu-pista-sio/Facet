// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Blueprint navbar divider: a 1x20 line with 8px on each side.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.ToolSeparator {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    horizontalPadding: vertical ? 8 : 0
    verticalPadding: vertical ? 0 : 8

    contentItem: Rectangle {
        implicitWidth: control.vertical ? 1 : 20
        implicitHeight: control.vertical ? 20 : 1
        color: Tokens.of(control.Blueprint.dark).divider
    }
}
