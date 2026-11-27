// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The square (CheckBox) or round (RadioButton) Blueprint control indicator.
// Spec section 7. Checked fills use Blueprint.intent (primary by default).
import QtQuick
import QtQuick.Shapes
import Facet.Blueprint

Item {
    id: root

    property bool radio
    property int checkState: Qt.Unchecked
    property int size: 16
    property bool dark
    property int intent: Blueprint.NoIntent
    property bool hovered
    property bool pressed
    property bool disabled
    property bool focusVisible

    readonly property bool on: checkState !== Qt.Unchecked
    readonly property int __intent: intent === Blueprint.NoIntent ? Blueprint.Primary : intent
    // Disabled glyph: white/60% at opacity .5.
    readonly property color __glyphColor: disabled ? Qt.rgba(1, 1, 1, 0.3) : "white"

    implicitWidth: size
    implicitHeight: size

    Rectangle {
        id: box
        anchors.fill: parent
        radius: root.radio ? width / 2 : Tokens.radius
        color: {
            if (root.on) {
                if (root.disabled)
                    return Tokens.alpha(Tokens.intentColor(root.__intent), 0.5)
                if (root.pressed)
                    return Tokens.intentPressedColor(root.__intent)
                if (root.hovered)
                    return Tokens.intentHoverColor(root.__intent)
                return Tokens.intentColor(root.__intent)
            }
            if (root.disabled)
                return Tokens.alpha(Colors.gray3, 0.15)
            if (root.pressed)
                return Tokens.alpha(Colors.gray3, 0.3)
            if (root.hovered)
                return Tokens.alpha(Colors.gray3, 0.15)
            return "transparent"
        }
        border.width: root.disabled ? 0 : 1
        border.color: {
            if (!root.on)
                return root.dark ? Colors.gray3 : Colors.gray2
            if (root.pressed)
                return Colors.gray2
            return root.dark ? Qt.rgba(1, 1, 1, 0.1) : Tokens.alpha(Colors.black, 0.2)
        }
    }

    // Tick and dash: Blueprint's 16-unit SVG paths, scaled with the box.
    Shape {
        visible: !root.radio && root.on
        width: 16
        height: 16
        scale: root.size / 16
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            strokeColor: "transparent"
            fillColor: root.__glyphColor
            PathSvg {
                path: root.checkState === Qt.PartiallyChecked
                      ? "M11.5 7.25a.75.75 0 0 1 0 1.5h-7a.75.75 0 0 1 0-1.5z"
                      : "M11.72 4.72a.75.75 0 1 1 1.06 1.06l-5.5 5.5a.75.75 0 0 1-1.06 0l-3-3a.75.75 0 1 1 1.06-1.06l2.47 2.47z"
            }
        }
    }

    // Radio dot: about 30% of the indicator size.
    Rectangle {
        visible: root.radio && root.on
        anchors.centerIn: parent
        width: Math.round(root.size * 0.3)
        height: width
        radius: width / 2
        color: root.__glyphColor
    }

    FocusRing {
        visible: root.focusVisible
        targetRadius: box.radius
        border.color: Tokens.of(root.dark).focus
    }
}
