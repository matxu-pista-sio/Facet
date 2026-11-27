// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint ProgressBar: an 8px pill whose meter carries animated diagonal
// stripes that move right to left, for determinate and indeterminate bars
// alike, as Blueprint does. An indeterminate bar shows a full-width meter.
//
//     ProgressBar { value: 0.4 }
//     ProgressBar { indeterminate: true; Blueprint.intent: Blueprint.Primary }
//     ProgressBar { value: 0.7; Blueprint.variant: Blueprint.Minimal }   // no stripes
//
// Turning the stripes off uses the existing Blueprint.variant property:
// Minimal draws a plain meter (Blueprint's stripes={false}). Stripes stop
// animating while the bar is invisible or disabled (animate={false}).
import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T
import Facet.Blueprint

T.ProgressBar {
    id: control

    readonly property bool __stripes: Blueprint.variant !== Blueprint.Minimal
    readonly property color __meterColor: Blueprint.intent === Blueprint.NoIntent
                                          ? Tokens.of(Blueprint.dark).meter
                                          : Tokens.intentColor(Blueprint.intent)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    contentItem: Item {
        id: content
        implicitWidth: 200
        implicitHeight: 8

        // Phase of the stripe pattern, 0..30px, animated right to left.
        property real phase: 0
        NumberAnimation on phase {
            from: 30
            to: 0
            duration: 300
            loops: Animation.Infinite
            running: control.__stripes && control.visible && control.enabled
        }

        Item {
            id: meter
            width: control.indeterminate ? content.width : control.position * content.width
            height: content.height
            x: control.mirrored ? content.width - width : 0
            Behavior on width {
                enabled: !control.indeterminate
                NumberAnimation {
                    duration: Tokens.layoutTransitionDuration
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Tokens.easeCurve
                }
            }

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    strokeColor: "transparent"
                    fillColor: control.__meterColor
                    PathRectangle {
                        width: meter.width
                        height: meter.height
                        radius: Math.min(meter.height, meter.width) / 2
                    }
                }
            }

            // Diagonal white/20% bands: a 45 degree gradient repeated every 30px.
            Shape {
                visible: control.__stripes
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    strokeColor: "transparent"
                    fillGradient: LinearGradient {
                        x1: content.phase
                        y1: 0
                        x2: content.phase + 15
                        y2: 15
                        spread: ShapeGradient.RepeatSpread
                        GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.2) }
                        GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0.2) }
                        GradientStop { position: 0.501; color: "transparent" }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                    PathRectangle {
                        width: meter.width
                        height: meter.height
                        radius: Math.min(meter.height, meter.width) / 2
                    }
                }
            }
        }
    }

    background: Rectangle {
        implicitWidth: 200
        implicitHeight: 8
        x: control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        width: control.availableWidth
        height: 8
        radius: height / 2
        color: Tokens.of(control.Blueprint.dark).track
    }
}
