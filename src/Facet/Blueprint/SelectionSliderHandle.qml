// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Blueprint slider handle (spec section 8): a 16px rounded square with a
// 1px dark ring and drop shadow, plus the value label shown while dragging.
// RangeSlider uses half-width handles with only the outer corners rounded.
import QtQuick
import QtQuick.Effects
import Facet.Blueprint

Item {
    id: root

    property bool dark
    property bool hovered
    property bool pressed
    property bool disabled
    property bool focusVisible
    property bool vertical
    property string labelText
    property bool showLabel
    property real topLeftRadius: Tokens.radius
    property real topRightRadius: Tokens.radius
    property real bottomLeftRadius: Tokens.radius
    property real bottomRightRadius: Tokens.radius

    implicitWidth: 16
    implicitHeight: 16

    RectangularShadow {
        visible: !root.disabled
        anchors.fill: parent
        offset.y: 1
        blur: root.hovered && !root.pressed ? 2 : 1
        radius: Tokens.radius
        color: root.dark ? Tokens.alpha(Colors.black, root.hovered ? 0.4 : 0.2)
                         : Tokens.alpha(Colors.black, root.hovered && !root.pressed ? 0.6 : 0.5)
    }

    // Light: outer 1px ring (0 0 0 1px #111418/50%).
    Rectangle {
        visible: !root.dark && !root.disabled
        anchors.fill: parent
        anchors.margins: -1
        topLeftRadius: root.topLeftRadius > 0 ? root.topLeftRadius + 1 : 0
        topRightRadius: root.topRightRadius > 0 ? root.topRightRadius + 1 : 0
        bottomLeftRadius: root.bottomLeftRadius > 0 ? root.bottomLeftRadius + 1 : 0
        bottomRightRadius: root.bottomRightRadius > 0 ? root.bottomRightRadius + 1 : 0
        color: Tokens.alpha(Colors.black, 0.5)
    }

    Rectangle {
        id: face
        anchors.fill: parent
        topLeftRadius: root.topLeftRadius
        topRightRadius: root.topRightRadius
        bottomLeftRadius: root.bottomLeftRadius
        bottomRightRadius: root.bottomRightRadius
        color: {
            if (root.disabled)
                return root.dark ? Colors.gray1 : Colors.gray5
            if (root.dark)
                return root.pressed ? Colors.gray4 : root.hovered ? Colors.gray3 : Colors.gray4
            return root.pressed ? "#dfe0e2" : root.hovered ? "#eeeff0" : "#f7f8f8"
        }
        // Dark: inset 1px white/10% ring.
        border.width: root.dark && !root.disabled ? 1 : 0
        border.color: Qt.rgba(1, 1, 1, 0.1)
    }

    FocusRing {
        visible: root.focusVisible
        targetRadius: Tokens.radius
        border.color: Tokens.of(root.dark).focus
    }

    // Value label: a small tooltip-like box below (or beside) the handle.
    Item {
        visible: root.showLabel && root.labelText.length > 0
        z: 10
        width: label.implicitWidth + 8
        height: label.implicitHeight + 4
        x: root.vertical ? root.width + 4 : Math.round((root.width - width) / 2)
        y: root.vertical ? Math.round((root.height - height) / 2) : root.height + 4

        RectangularShadow {
            anchors.fill: parent
            offset.y: root.dark ? 2 : 10
            blur: root.dark ? 4 : 15
            spread: root.dark ? 0 : -3
            radius: Tokens.radius
            color: Tokens.alpha(Colors.black, root.dark ? 0.4 : 0.1)
        }
        Rectangle {
            anchors.fill: parent
            radius: Tokens.radius
            color: root.dark ? Colors.lightGray3 : Colors.darkGray5
        }
        Text {
            id: label
            anchors.centerIn: parent
            text: root.labelText
            font.pixelSize: Tokens.fontSizeSmall
            color: root.dark ? Colors.darkGray5 : Colors.lightGray5
        }
    }
}
