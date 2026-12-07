// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// ScrollIndicator: the non-interactive sibling of ScrollBar, a 4px fully
// rounded colorTextPlaceholder thumb shown while scrolling (see ScrollBar.qml
// for the antd reference).
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.ScrollIndicator {
    id: control

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 2

    contentItem: Rectangle {
        implicitWidth: 4
        implicitHeight: 4
        radius: 2
        color: control.__t.colorTextPlaceholder
        visible: control.size < 1.0
        opacity: control.active ? 1 : 0

        Behavior on opacity {
            SequentialAnimation {
                PauseAnimation { duration: control.active ? 0 : 450 }
                NumberAnimation { duration: control.__t.motionDurationMid }
            }
        }
    }
}
