// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// SplitView with a Blueprint divider: a 1px line inside a 5px grab area,
// turning blue (2px) while hovered or dragged.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.SplitView {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    handle: Item {
        id: handle
        readonly property bool horizontal: control.orientation === Qt.Horizontal
        readonly property bool active: T.SplitHandle.pressed || T.SplitHandle.hovered

        implicitWidth: horizontal ? 5 : control.width
        implicitHeight: horizontal ? control.height : 5

        Rectangle {
            anchors.centerIn: parent
            width: handle.horizontal ? (handle.active ? 2 : 1) : parent.width
            height: handle.horizontal ? parent.height : (handle.active ? 2 : 1)
            color: handle.active ? Colors.blue3 : Tokens.of(control.Blueprint.dark).divider
        }
    }
}
