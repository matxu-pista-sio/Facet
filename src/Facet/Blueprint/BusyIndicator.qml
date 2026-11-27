// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// BusyIndicator drawn as a spinning Blueprint Spinner. Blueprint.size picks
// the Blueprint spinner sizes: Small 20, Medium 50 (default), Large 100.
//
//     BusyIndicator { running: model.loading }
//     BusyIndicator { Blueprint.size: Blueprint.Small; Blueprint.intent: Blueprint.Primary }
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.BusyIndicator {
    id: control

    readonly property int __size: Blueprint.size === Blueprint.Small ? 20
                                : Blueprint.size === Blueprint.Large ? 100 : 50

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 0

    contentItem: Spinner {
        size: Math.max(10, Math.min(control.availableWidth, control.availableHeight) || control.__size)
        implicitWidth: control.__size
        implicitHeight: control.__size
        running: control.running && control.visible
        // Blueprint.intent does not propagate, so hand it to the spinner.
        Blueprint.intent: control.Blueprint.intent
        opacity: control.running ? 1 : 0
        Behavior on opacity {
            OpacityAnimator { duration: Tokens.transitionDuration }
        }
    }
}
