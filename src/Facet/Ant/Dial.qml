// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Dial in antd slider colors (antd has no dial): a 4px colorFillTertiary rail
// around Qt's -140..140 degree range, the colorPrimaryBorder track up to the
// value and the slider handle on the arc.
//
//     Dial { from: 0; to: 100; value: 40 }
import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T
import Facet.Ant

T.Dial {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property real __railSize: 4
    readonly property real __radius: Math.max(0, Math.min(width - leftPadding - rightPadding,
                                                          height - topPadding - bottomPadding) / 2 - 12)
    readonly property real __cx: leftPadding + (width - leftPadding - rightPadding) / 2
    readonly property real __cy: topPadding + (height - topPadding - bottomPadding) / 2
    readonly property bool __handleActive: (pressed || visualFocus || handleHover.hovered) && enabled

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset, 96)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset, 96)
    padding: 6

    background: Shape {
        preferredRendererType: Shape.CurveRenderer

        // Rail over the whole range.
        ShapePath {
            strokeColor: control.hovered && control.enabled ? control.__t.colorFillSecondary : control.__t.colorFillTertiary
            strokeWidth: control.__railSize
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: control.__cx; centerY: control.__cy
                radiusX: control.__radius; radiusY: control.__radius
                startAngle: -140 - 90; sweepAngle: 280
            }
        }
        // Track from the start of the range to the value.
        ShapePath {
            strokeColor: !control.enabled ? control.__t.colorBgContainerDisabled
                       : control.hovered ? control.__t.colorPrimaryBorderHover : control.__t.colorPrimaryBorder
            strokeWidth: control.__railSize
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: control.__cx; centerY: control.__cy
                radiusX: control.__radius; radiusY: control.__radius
                startAngle: -140 - 90; sweepAngle: Math.max(0.01, control.angle + 140)
            }
        }
    }

    handle: SelectionSliderHandle {
        readonly property real rad: (control.angle - 90) * Math.PI / 180
        x: control.__cx + control.__radius * Math.cos(rad) - width / 2
        y: control.__cy + control.__radius * Math.sin(rad) - height / 2
        token: control.__t
        active: control.__handleActive
        sliderHovered: control.hovered
        enabled: control.enabled

        HoverHandler {
            id: handleHover
        }
    }
}
