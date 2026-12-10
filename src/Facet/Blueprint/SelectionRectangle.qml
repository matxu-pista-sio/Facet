// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// SelectionRectangle handles in Blueprint primary: a 12px #2d72d2 dot with a
// 2px ring in the surface color and a 1px dark outline (like Blueprint's
// slider handle shadow), turning #215db0 while dragged, inside a 24px touch
// area. Blueprint has no selection handles; the colors are its primary
// intent.
//
//     TableView { id: table; selectionModel: ItemSelectionModel { } ... }
//     SelectionRectangle { target: table }
//
// Spec section 40.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.SelectionRectangle {
    id: control

    topLeftHandle: Handle { }
    bottomRightHandle: Handle { }

    component Handle: Item {
        id: handle

        readonly property T.SelectionRectangle selectionRectangle: SelectionRectangle.control
        readonly property bool dark: handle.Blueprint.dark

        implicitWidth: 24
        implicitHeight: 24
        visible: handle.selectionRectangle ? handle.selectionRectangle.active : false

        // Outline (0 0 0 1px #111418/50%, as on the slider handle).
        Rectangle {
            anchors.centerIn: parent
            width: 17
            height: 17
            radius: width / 2
            color: Tokens.alpha(Colors.black, handle.dark ? 0.6 : 0.3)
        }
        Rectangle {
            anchors.centerIn: parent
            width: 16
            height: 16
            radius: width / 2
            color: handle.dark ? Colors.darkGray2 : Colors.white
        }
        Rectangle {
            anchors.centerIn: parent
            width: 12
            height: 12
            radius: width / 2
            color: handle.SelectionRectangle.dragging ? Colors.blue2 : Colors.blue3
        }
    }
}
