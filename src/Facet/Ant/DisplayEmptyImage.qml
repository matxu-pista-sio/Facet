// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd's default Empty illustration (empty/empty.js), 184 x 152, drawn with
// Shape and recolored from the theme like antd does (solid mixes of fill
// tokens over colorBgContainer).
import QtQuick
import QtQuick.Shapes
import Facet.Ant

Item {
    id: root

    required property AntToken token

    readonly property DisplayColors __colors: DisplayColors { token: root.token }
    readonly property color panelBg: __colors.solid(token.colorFillTertiary, token.colorBgContainer)
    readonly property color borderColor: __colors.solid(token.colorTextQuaternary, token.colorBgContainer)
    readonly property color detailColor: __colors.solid(token.colorFill, token.colorBgContainer)
    readonly property color shadowColor: __colors.solid(token.colorFillSecondary, token.colorBgContainer)
    readonly property color iconColor: token.colorBgContainer

    implicitWidth: 184
    implicitHeight: 152

    Shape {
        x: 24
        y: 31.7
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: Qt.rgba(root.shadowColor.r, root.shadowColor.g, root.shadowColor.b, 0.8)
            fillRule: ShapePath.OddEvenFill
            PathSvg { path: "M 0 106.9 A 67.8 12.7 0 1 0 135.6 106.9 A 67.8 12.7 0 1 0 0 106.9 Z" }
        }
        ShapePath {
            strokeWidth: -1
            fillColor: root.borderColor
            fillRule: ShapePath.OddEvenFill
            PathSvg { path: "M122 69.7 98.1 40.2a6 6 0 0 0-4.6-2.2H42.1a6 6 0 0 0-4.6 2.2l-24 29.5V85H122z" }
        }
        ShapePath {
            strokeWidth: -1
            fillColor: root.panelBg
            fillRule: ShapePath.OddEvenFill
            PathSvg { path: "M33.8 0h68a4 4 0 0 1 4 4v93.3a4 4 0 0 1-4 4h-68a4 4 0 0 1-4-4V4a4 4 0 0 1 4-4" }
        }
        ShapePath {
            strokeWidth: -1
            fillColor: root.detailColor
            fillRule: ShapePath.OddEvenFill
            PathSvg {
                path: "M42.7 10h50.2a2 2 0 0 1 2 2v25a2 2 0 0 1-2 2H42.7a2 2 0 0 1-2-2V12a2 2 0 0 1 2-2m.2 39.8h49.8a2.3 2.3 0 1 1 0 4.5H42.9a2.3 2.3 0 0 1 0-4.5m0 11.7h49.8a2.3 2.3 0 1 1 0 4.6H42.9a2.3 2.3 0 0 1 0-4.6m79 43.5a7 7 0 0 1-6.8 5.4H20.5a7 7 0 0 1-6.7-5.4l-.2-1.8V69.7h26.3c2.9 0 5.2 2.4 5.2 5.4s2.4 5.4 5.3 5.4h34.8c2.9 0 5.3-2.4 5.3-5.4s2.3-5.4 5.2-5.4H122v33.5q0 1-.2 1.8"
            }
        }
    }
    Shape {
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: root.detailColor
            fillRule: ShapePath.OddEvenFill
            PathSvg {
                path: "m149.1 33.3-6.8 2.6a1 1 0 0 1-1.3-1.2l2-6.2q-4.1-4.5-4.2-10.4c0-10 10.1-18.1 22.6-18.1S184 8.1 184 18.1s-10.1 18-22.6 18q-6.8 0-12.3-2.8"
            }
        }
    }
    Shape {
        x: 149.7
        y: 15.4
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: root.iconColor
            fillRule: ShapePath.OddEvenFill
            PathSvg { path: "M 17.9 3.2 A 2.8 2.8 0 1 0 23.5 3.2 A 2.8 2.8 0 1 0 17.9 3.2 Z M5.7 5.6H0L2.9.7zM9.3.7h5v5h-5z" }
        }
    }
}
