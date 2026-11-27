// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Blueprint's keyboard focus outline: 2px, 2px outside the target, following
// its corner radius. Put it inside the background item and bind `visible` to
// the control's `visualFocus`.
import QtQuick

Rectangle {
    property real targetRadius: 4
    property real offset: 2
    property real lineWidth: 2

    anchors.fill: parent
    anchors.margins: -(offset + lineWidth)
    radius: targetRadius > 0 ? targetRadius + offset + lineWidth : 0
    color: "transparent"
    border.width: lineWidth
    z: 100
}
