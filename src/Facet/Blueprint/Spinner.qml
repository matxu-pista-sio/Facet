// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Spinner: an indeterminate (spinning) or determinate progress ring.
//
//     Spinner { }                         // 50px, spinning
//     Spinner { size: 20; value: 0.4 }    // determinate
//     Spinner { Blueprint.intent: Blueprint.Primary }
import QtQuick
import QtQuick.Shapes
import Facet.Blueprint

Item {
    id: root

    // Diameter in pixels. Blueprint sizes: 20 (small), 50 (standard), 100 (large).
    property int size: 50
    // A value in [0, 1] makes the spinner determinate; a negative value spins.
    property real value: -1
    property bool running: visible
    // Head and track colors; default to the intent / theme colors.
    property color color: Blueprint.intent !== Blueprint.NoIntent ? Tokens.intentColor(Blueprint.intent)
                                                                  : tokens.meter
    property color trackColor: tokens.track

    readonly property bool indeterminate: value < 0
    readonly property ThemeTokens tokens: Tokens.of(Blueprint.dark)
    // Blueprint scales its 100-unit SVG viewBox: stroke = min(16, 400/size) units.
    readonly property real strokeUnits: Math.min(16, 400 / Math.max(size, 10))
    readonly property real strokeWidth: strokeUnits * size / (90 + strokeUnits)
    readonly property real ringRadius: (90 * size / (90 + strokeUnits)) / 2

    implicitWidth: size
    implicitHeight: size

    Shape {
        id: shape
        anchors.centerIn: parent
        width: root.size
        height: root.size
        preferredRendererType: Shape.CurveRenderer
        rotation: 0

        // Track
        ShapePath {
            strokeColor: root.trackColor
            strokeWidth: root.strokeWidth
            fillColor: "transparent"
            PathAngleArc {
                centerX: root.size / 2; centerY: root.size / 2
                radiusX: root.ringRadius; radiusY: root.ringRadius
                startAngle: 0; sweepAngle: 360
            }
        }
        // Head
        ShapePath {
            strokeColor: root.color
            strokeWidth: root.strokeWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.size / 2; centerY: root.size / 2
                radiusX: root.ringRadius; radiusY: root.ringRadius
                startAngle: -90
                sweepAngle: root.indeterminate ? 90 : 360 * Math.max(0, Math.min(1, root.value))
                Behavior on sweepAngle {
                    enabled: !root.indeterminate
                    NumberAnimation { duration: Tokens.layoutTransitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
                }
            }
        }

        RotationAnimator on rotation {
            from: 0; to: 360
            duration: 500
            loops: Animation.Infinite
            running: root.indeterminate && root.running
        }
    }
}
