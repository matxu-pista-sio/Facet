// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The modal backdrop of Blueprint overlays: #111418 at 70%, faded in/out.
import QtQuick
import Facet.Blueprint

Rectangle {
    color: Tokens.alpha(Colors.black, 0.7)
    Behavior on opacity {
        NumberAnimation { duration: Tokens.layoutTransitionDuration }
    }
}
