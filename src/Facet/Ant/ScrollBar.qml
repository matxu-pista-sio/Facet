// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// ScrollBar. antd leaves scrollbars to the browser; the one it draws itself
// (the virtual Table scrollbar, table/style) is a fully rounded thumb in
// colorTextPlaceholder on a colorSplit track. Facet uses that look as a quiet
// overlay: a 6px thumb that appears while scrolling or hovered, grows to 8px
// (tableScrollThumbSize) over a colorSplit track when hovered, darkens to
// colorTextTertiary on hover and colorTextSecondary while dragged, and fades
// out 450 ms after the last scroll.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.ScrollBar {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property bool __expanded: hovered || pressed
    readonly property bool __shown: policy === T.ScrollBar.AlwaysOn
                                    || (size < 1.0 && (active || hovered) && policy !== T.ScrollBar.AlwaysOff)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 2
    visible: policy !== T.ScrollBar.AlwaysOff
    minimumSize: orientation === Qt.Horizontal ? height / width : width / height

    contentItem: Item {
        // The item is always 8px thick; the visible thumb narrows to 6px at rest.
        implicitWidth: control.interactive ? 8 : 4
        implicitHeight: control.interactive ? 8 : 4
        opacity: control.__shown ? 1 : 0

        Rectangle {
            property real thickness: control.__expanded ? 8 : 6
            anchors.centerIn: parent
            width: control.horizontal ? parent.width : thickness
            height: control.horizontal ? thickness : parent.height
            radius: Math.min(width, height) / 2
            color: control.pressed ? control.__t.colorTextSecondary
                 : control.hovered ? control.__t.colorTextTertiary
                 : control.__t.colorTextPlaceholder

            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationMid }
            }
            Behavior on thickness {
                NumberAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
            }
        }

        Behavior on opacity {
            SequentialAnimation {
                // Linger after scrolling stops, then fade out.
                PauseAnimation { duration: control.__shown ? 0 : 450 }
                NumberAnimation { duration: control.__t.motionDurationMid }
            }
        }
    }

    background: Rectangle {
        implicitWidth: control.interactive ? 12 : 8
        implicitHeight: control.interactive ? 12 : 8
        radius: Math.min(width, height) / 2
        color: control.__t.colorSplit
        opacity: control.__expanded && control.__shown ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: control.__t.motionDurationMid }
        }
    }
}
