// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Blueprint Switch track and knob. Spec section 7: 28x16 track (35x20 large),
// 12px knob (16 large) inset 2px; the track colors are the same in both themes.
import QtQuick
import Facet.Blueprint

Item {
    id: root

    property bool checked
    property bool large
    property bool dark
    property int intent: Blueprint.NoIntent
    property bool hovered
    property bool pressed
    property bool disabled
    property bool focusVisible
    property bool mirrored

    readonly property int __intent: intent === Blueprint.NoIntent ? Blueprint.Primary : intent
    readonly property int __knob: large ? 16 : 12

    implicitWidth: large ? 35 : 28
    implicitHeight: large ? 20 : 16

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: {
            if (root.checked) {
                if (root.disabled)
                    return Tokens.alpha(Tokens.intentColor(root.__intent), 0.5)
                if (root.pressed)
                    return Tokens.intentPressedColor(root.__intent)
                if (root.hovered)
                    return Tokens.intentHoverColor(root.__intent)
                return Tokens.intentColor(root.__intent)
            }
            const a = root.disabled ? 0.15 : root.pressed ? 0.5 : root.hovered ? 0.4 : 0.3
            return Tokens.alpha(Colors.gray3, a)
        }
        Behavior on color {
            ColorAnimation {
                duration: Tokens.transitionDuration
                easing.type: Easing.Bezier
                easing.bezierCurve: Tokens.easeCurve
            }
        }
    }

    Item {
        id: knob
        width: root.__knob
        height: root.__knob
        y: (root.height - height) / 2
        x: (root.checked !== root.mirrored) ? root.width - width - 2 : 2
        Behavior on x {
            NumberAnimation {
                duration: Tokens.transitionDuration
                easing.type: Easing.Bezier
                easing.bezierCurve: Tokens.easeCurve
            }
        }

        // Outer 1px dark ring (box-shadow 0 0 0 1px #111418/50%).
        Rectangle {
            visible: !root.disabled
            anchors.fill: parent
            anchors.margins: -1
            radius: width / 2
            color: Tokens.alpha(Colors.black, 0.5)
        }
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: root.disabled ? Qt.rgba(1, 1, 1, root.checked ? 0.5 : 0.8) : "white"
        }
    }

    FocusRing {
        visible: root.focusVisible
        targetRadius: track.radius
        border.color: Tokens.of(root.dark).focus
    }
}
