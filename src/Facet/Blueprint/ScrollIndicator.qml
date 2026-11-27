// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A thin (4px) non-interactive version of the Facet.Blueprint scrollbar.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.ScrollIndicator {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 2

    contentItem: Rectangle {
        implicitWidth: 4
        implicitHeight: 4
        radius: 2
        color: control.Blueprint.dark ? Tokens.alpha(Colors.gray4, 0.3) : Tokens.alpha(Colors.gray1, 0.4)
        visible: control.size < 1.0
        opacity: 0.0

        states: State {
            name: "active"
            when: control.active
            PropertyChanges { control.contentItem.opacity: 1.0 }
        }
        transitions: Transition {
            from: "active"
            SequentialAnimation {
                PauseAnimation { duration: 600 }
                NumberAnimation { target: control.contentItem; duration: Tokens.layoutTransitionDuration; property: "opacity"; to: 0.0 }
            }
        }
    }
}
