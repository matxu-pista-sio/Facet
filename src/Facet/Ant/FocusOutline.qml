// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd's :focus-visible outline: lineWidthFocus (3px) of colorPrimaryBorder,
// 1px outside the control, following its corner radius. Bind `visible` to
// the control's visualFocus.
import QtQuick

Rectangle {
    property real targetRadius: 6
    property real offset: 1
    property real lineWidth: 3

    anchors.fill: parent
    anchors.margins: -(offset + lineWidth)
    radius: targetRadius > 0 ? targetRadius + offset + lineWidth : 0
    color: "transparent"
    border.width: lineWidth
    z: 100
}
