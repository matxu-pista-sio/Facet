// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The popover of DateInput and DateRangeInput (spec sections 16 and 38): the
// Blueprint popover surface with its arrow, centered under its parent 15px
// away (over it when there is no room below), opening with the 300 ms
// bounce from the arrow's side. It does not take the keyboard focus, so
// typing stays in the input.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T
import Facet.Blueprint

T.Popup {
    id: control

    // Placed above the parent (set when it opens).
    property bool above
    readonly property bool __dark: Blueprint.dark
    readonly property real __gap: 15

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // Popups attach to their window's Blueprint object; follow the parent's theme.
    Blueprint.theme: parent ? parent.Blueprint.theme : Blueprint.System

    padding: 0
    margins: 8
    x: parent ? (parent.width - width) / 2 : 0
    y: parent ? (above ? -height - __gap : parent.height + __gap) : 0
    transformOrigin: above ? Item.Bottom : Item.Top
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent

    onAboutToShow: {
        const overlay = T.Overlay.overlay
        if (!parent || !overlay)
            return
        const top = parent.mapToItem(overlay, 0, 0).y
        const below = overlay.height - (top + parent.height + __gap) - margins
        above = below < implicitHeight && top - __gap - margins >= implicitHeight
    }

    enter: Transition {
        NumberAnimation { property: "scale"; from: 0.3; to: 1; duration: 300; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.bounceCurve }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Tokens.transitionDuration }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Tokens.transitionDuration }
    }

    background: SurfaceBackground {
        color: Tokens.of(control.__dark).popover
        dark: control.__dark
        elevation: 3
        radius: Tokens.radius
        outerBorder: control.__dark ? "#5e6064" : "transparent"

        // Blueprint's arrow: a 30px SVG pointing at the parent's center, its
        // tip 11px outside the surface.
        Shape {
            readonly property real center: control.parent
                ? Math.max(Tokens.radius + 15, Math.min(control.width - Tokens.radius - 15,
                                                        control.parent.width / 2 - control.x))
                : control.width / 2
            x: center - 15
            y: control.above ? parent.height - 30 + 11 : -11
            width: 30
            height: 30
            rotation: control.above ? -90 : 90
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: "transparent"
                fillColor: control.__dark ? "#777a7e" : Tokens.alpha(Colors.black, 0.1)
                PathSvg {
                    path: "M8.11 6.302c1.015-.936 1.887-2.922 1.887-4.297v26c0-1.378-.868-3.357-1.888-4.297L.925 17.09c-1.237-1.14-1.233-3.034 0-4.17L8.11 6.302z"
                }
            }
            ShapePath {
                strokeColor: "transparent"
                fillColor: Tokens.of(control.__dark).popover
                PathSvg {
                    path: "M8.787 7.036c1.22-1.125 2.21-3.376 2.21-5.03V0v30-2.005c0-1.654-.983-3.9-2.21-5.03l-7.183-6.616c-.81-.746-.802-1.96 0-2.7l7.182-6.614z"
                }
            }
        }
    }

    T.Overlay.modal: OverlayBackdrop { }
    T.Overlay.modeless: Rectangle { color: "transparent" }
}
