// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd's simple Empty illustration (empty/simple.js), 64 x 41, drawn with
// Shape and recolored from the theme.
import QtQuick
import QtQuick.Shapes
import Facet.Ant

Item {
    id: root

    required property AntToken token

    readonly property DisplayColors __colors: DisplayColors { token: root.token }
    readonly property color borderColor: __colors.solid(token.colorFill, token.colorBgContainer)
    readonly property color shadowColor: __colors.solid(token.colorFillTertiary, token.colorBgContainer)
    readonly property color contentColor: __colors.solid(token.colorFillQuaternary, token.colorBgContainer)

    implicitWidth: 64
    implicitHeight: 41

    Shape {
        y: 1
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: root.shadowColor
            PathSvg { path: "M 0 33 A 32 7 0 1 0 64 33 A 32 7 0 1 0 0 33 Z" }
        }
        ShapePath {
            strokeColor: root.borderColor
            strokeWidth: 1
            fillColor: "transparent"
            PathSvg { path: "M55 12.8 44.9 1.3Q44 0 42.9 0H21.1q-1.2 0-2 1.3L9 12.8V22h46z" }
        }
        ShapePath {
            strokeColor: root.borderColor
            strokeWidth: 1
            fillColor: root.contentColor
            PathSvg {
                path: "M41.6 16c0-1.7 1-3 2.2-3H55v18.1c0 2.2-1.3 3.9-3 3.9H12c-1.7 0-3-1.7-3-3.9V13h11.2c1.2 0 2.2 1.3 2.2 3s1 2.9 2.2 2.9h14.8c1.2 0 2.2-1.4 2.2-3"
            }
        }
    }
}
