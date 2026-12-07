// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// SplitView with the antd Splitter bar (splitter/style): a 2px
// (splitBarSize) line in controlItemBgHover, controlItemBgActive when hovered
// and controlItemBgActiveHover while dragged, with a 2x20 colorFill grip in
// the middle. The grab area is splitTriggerSize (6px) wide.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.SplitView {
    id: control

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    handle: Rectangle {
        id: bar

        readonly property bool horizontal: control.orientation === Qt.Horizontal

        implicitWidth: horizontal ? 2 : control.width
        implicitHeight: horizontal ? control.height : 2
        color: T.SplitHandle.pressed ? control.__t.controlItemBgActiveHover
             : T.SplitHandle.hovered ? control.__t.controlItemBgActive
             : control.__t.controlItemBgHover

        // splitTriggerSize: a 6px hit area centred on the 2px bar.
        containmentMask: Item {
            x: bar.horizontal ? (bar.width - width) / 2 : 0
            y: bar.horizontal ? 0 : (bar.height - height) / 2
            width: bar.horizontal ? 6 : bar.width
            height: bar.horizontal ? bar.height : 6
        }

        // The grip (splitBarDraggableSize).
        Rectangle {
            anchors.centerIn: parent
            width: bar.horizontal ? 2 : 20
            height: bar.horizontal ? 20 : 2
            color: control.__t.colorFill
        }
    }
}
