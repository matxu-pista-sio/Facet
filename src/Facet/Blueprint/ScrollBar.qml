// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint does not style scrollbars (browsers draw native ones). This is a
// quiet overlay scrollbar in the same spirit: an 8px rounded thumb in muted
// gray that shows while scrolling or hovered and fades out afterwards.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.ScrollBar {
    id: control

    readonly property bool __dark: Blueprint.dark

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 2
    visible: control.policy !== T.ScrollBar.AlwaysOff
    minimumSize: orientation === Qt.Horizontal ? height / width : width / height

    contentItem: Rectangle {
        implicitWidth: control.interactive ? 8 : 4
        implicitHeight: control.interactive ? 8 : 4
        radius: Tokens.radius
        color: {
            const strong = control.pressed || control.hovered
            return control.__dark ? Tokens.alpha(Colors.gray4, strong ? 0.5 : 0.3)
                                  : Tokens.alpha(Colors.gray1, strong ? 0.6 : 0.4)
        }
        opacity: 0.0

        states: State {
            name: "active"
            when: control.policy === T.ScrollBar.AlwaysOn || (control.active && control.size < 1.0)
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
