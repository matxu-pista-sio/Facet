// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A plain surface in the app background color, with 20px Blueprint padding.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Pane {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)
    padding: 20

    background: Rectangle {
        color: Tokens.of(control.Blueprint.dark).appBackground
    }
}
