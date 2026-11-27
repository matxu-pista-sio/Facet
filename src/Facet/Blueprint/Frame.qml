// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A Frame is a Blueprint Card at elevation 0. Use Card for elevation and
// interactive cards.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Frame {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)
    padding: 20

    background: SurfaceBackground {
        color: Tokens.of(control.Blueprint.dark).surface
        dark: control.Blueprint.dark
        radius: Tokens.radius
    }
}
