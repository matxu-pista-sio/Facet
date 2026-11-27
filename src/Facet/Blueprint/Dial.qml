// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Dial in Blueprint colors (Blueprint has no dial): a slider-like arc with a
// track, an intent-colored fill (primary when unset) and a slider handle.
//
//     Dial { from: 0; to: 100; value: 40 }
import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T
import Facet.Blueprint

T.Dial {
    id: control

    readonly property int __intent: Blueprint.intent === Blueprint.NoIntent ? Blueprint.Primary : Blueprint.intent
    readonly property real __size: Math.min(availableWidth, availableHeight)
    readonly property real __radius: __size / 2 - 8

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset, 80)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset, 80)
    opacity: enabled ? 1 : 0.5

    background: Shape {
        x: control.leftPadding + (control.availableWidth - width) / 2
        y: control.topPadding + (control.availableHeight - height) / 2
        width: control.__size
        height: control.__size
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Tokens.of(control.Blueprint.dark).track
            strokeWidth: 6
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: control.__size / 2
                centerY: control.__size / 2
                radiusX: control.__radius
                radiusY: control.__radius
                startAngle: control.startAngle - 90
                sweepAngle: control.endAngle - control.startAngle
            }
        }
        ShapePath {
            strokeColor: Tokens.intentColor(control.__intent)
            strokeWidth: 6
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: control.__size / 2
                centerY: control.__size / 2
                radiusX: control.__radius
                radiusY: control.__radius
                startAngle: control.startAngle - 90
                sweepAngle: control.angle - control.startAngle
            }
        }
    }

    handle: SelectionSliderHandle {
        readonly property real __rad: (control.angle - 90) * Math.PI / 180
        x: control.background.x + control.__size / 2 + control.__radius * Math.cos(__rad) - width / 2
        y: control.background.y + control.__size / 2 + control.__radius * Math.sin(__rad) - height / 2
        rotation: control.angle
        dark: control.Blueprint.dark
        hovered: control.hovered
        pressed: control.pressed
        disabled: !control.enabled
        focusVisible: control.visualFocus
    }
}
