// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// SelectionRectangle (the cell selection handles of a TableView). antd has
// no selection rectangle, so the handles reuse antd's Slider handle: a
// colorBgElevated circle with a 2px colorPrimaryBorder ring that grows and
// turns colorPrimary while hovered or dragged. Each handle keeps a 28px
// touch target, like Qt's Basic style.
//
//     TableView {
//         id: table
//         selectionModel: ItemSelectionModel { }
//         ...
//     }
//     SelectionRectangle { target: table }
//
// (No `pragma ComponentBehavior: Bound` here: SelectionRectangle creates
// the handles in its own context, which bound components refuse.)
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.SelectionRectangle {
    id: control

    topLeftHandle: Handle { }
    bottomRightHandle: Handle { }

    component Handle: Item {
        id: handle

        property Item control: T.SelectionRectangle.control

        width: 28
        height: 28
        visible: T.SelectionRectangle.control.active

        HoverHandler {
            id: hover
        }

        SelectionSliderHandle {
            anchors.centerIn: parent
            token: handle.Ant.token
            active: hover.hovered || handle.T.SelectionRectangle.dragging
            enabled: !handle.control || handle.control.enabled
        }
    }
}
