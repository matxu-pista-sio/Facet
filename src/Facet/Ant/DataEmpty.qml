// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd's "simple" Empty (empty/simple.js): the 64x41 inbox image shown at
// 40px height with a description below, in the "normal" Empty layout used
// by Table and List placeholders (32px vertical margin).
import QtQuick
import QtQuick.Shapes
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property string description: qsTr("No data")

    readonly property color __border: Qt.tint(token.colorBgContainer, token.colorFill)
    readonly property color __shadow: Qt.tint(token.colorBgContainer, token.colorFillTertiary)
    readonly property color __content: Qt.tint(token.colorBgContainer, token.colorFillQuaternary)

    implicitWidth: Math.max(image.width, label.implicitWidth)
    implicitHeight: 2 * token.marginXL + image.height + token.marginXS + label.implicitHeight

    // The 64x41 image drawn at 40px height.
    Item {
        id: image
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.token.marginXL
        width: 64 * 40 / 41
        height: 40

        Shape {
            width: 64
            height: 41
            preferredRendererType: Shape.CurveRenderer
            transform: Scale { xScale: 40 / 41; yScale: 40 / 41 }

            // The SVG's translate(0 1) is folded into the coordinates.
            ShapePath {
                strokeColor: "transparent"
                fillColor: root.__shadow
                PathAngleArc {
                    centerX: 32; centerY: 34
                    radiusX: 32; radiusY: 7
                    startAngle: 0; sweepAngle: 360
                }
            }
            ShapePath {
                strokeColor: root.__border
                strokeWidth: 1
                fillColor: "transparent"
                PathSvg { path: "M55 13.8 44.9 2.3Q44 1 42.9 1H21.1q-1.2 0-2 1.3L9 13.8V23h46z" }
            }
            ShapePath {
                strokeColor: root.__border
                strokeWidth: 1
                fillColor: root.__content
                PathSvg { path: "M41.6 17c0-1.7 1-3 2.2-3H55v18.1c0 2.2-1.3 3.9-3 3.9H12c-1.7 0-3-1.7-3-3.9V14h11.2c1.2 0 2.2 1.3 2.2 3s1 2.9 2.2 2.9h14.8c1.2 0 2.2-1.4 2.2-3" }
            }
        }
    }

    Text {
        id: label
        anchors.horizontalCenter: parent.horizontalCenter
        y: image.y + image.height + root.token.marginXS
        text: root.description
        font.pixelSize: root.token.fontSize
        color: root.token.colorTextDescription
    }
}
