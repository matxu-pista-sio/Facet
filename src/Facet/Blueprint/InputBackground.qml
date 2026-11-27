// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Background of Blueprint text inputs (spec section 5): fill, inset 1px ring,
// the 1px inner shade (top in light, bottom in dark) and the focus ring,
// which is 1px inside plus 1px (2px with an intent) outside the box, faded in
// over 100 ms. Inputs do not use the FocusRing outline.
import QtQuick
import Facet.Blueprint

Item {
    id: root

    property bool dark
    property int intent: Blueprint.NoIntent
    property bool focused
    property bool readOnly
    property real radius: Tokens.radius

    readonly property ThemeTokens __t: Tokens.of(dark)
    readonly property bool __hasIntent: intent !== Blueprint.NoIntent
    readonly property color __focusColor: __hasIntent ? Tokens.alpha(Tokens.intentRingColor(intent, dark), 0.752)
                                                      : __t.focus
    readonly property color __ringColor: {
        if (!enabled)
            return "transparent"
        if (focused)
            return __focusColor
        if (readOnly)
            return dark ? Tokens.alpha(Colors.black, 0.4) : Tokens.alpha(Colors.gray1, 0.12)
        if (__hasIntent)
            return Tokens.intentRingColor(intent, dark)
        return __t.inputRing
    }

    // Outer half of the focus ring.
    Rectangle {
        readonly property real w: root.__hasIntent ? 2 : 1
        anchors.fill: parent
        anchors.margins: -w
        radius: root.radius + w
        color: "transparent"
        border.width: w
        border.color: root.__focusColor
        opacity: root.focused && root.enabled ? 1 : 0
        Behavior on opacity {
            NumberAnimation { duration: Tokens.transitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.enabled ? root.__t.inputBackground : root.__t.inputDisabledBackground
    }

    // Inner shade: inset 0 1px 1px (light, top) or inset 0 -1px 1px (dark, bottom).
    Rectangle {
        visible: root.enabled && !root.readOnly
        x: root.radius / 2
        width: parent.width - root.radius
        y: root.dark ? parent.height - 2 : 1
        height: 1
        color: Tokens.alpha(root.__t.inputShade, root.focused && !root.dark ? 0.33 : 0.5)
    }

    // Inner ring (inset 0 0 0 1px).
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        border.width: 1
        border.color: root.__ringColor
        Behavior on border.color {
            ColorAnimation { duration: Tokens.transitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
        }
    }
}
