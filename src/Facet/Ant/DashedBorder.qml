// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A CSS `border-style: dashed` rounded border (Rectangle cannot dash).
import QtQuick
import QtQuick.Shapes

Shape {
    id: root

    property color color: "black"
    property real lineWidth: 1
    property real radius: 6
    property real topLeftRadius: radius
    property real topRightRadius: radius
    property real bottomLeftRadius: radius
    property real bottomRightRadius: radius

    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: root.color
        strokeWidth: root.lineWidth
        strokeStyle: ShapePath.DashLine
        dashPattern: [3, 3]
        fillColor: "transparent"
        PathRectangle {
            x: root.lineWidth / 2
            y: root.lineWidth / 2
            width: root.width - root.lineWidth
            height: root.height - root.lineWidth
            topLeftRadius: Math.max(0, root.topLeftRadius - root.lineWidth / 2)
            topRightRadius: Math.max(0, root.topRightRadius - root.lineWidth / 2)
            bottomLeftRadius: Math.max(0, root.bottomLeftRadius - root.lineWidth / 2)
            bottomRightRadius: Math.max(0, root.bottomRightRadius - root.lineWidth / 2)
        }
    }
}
