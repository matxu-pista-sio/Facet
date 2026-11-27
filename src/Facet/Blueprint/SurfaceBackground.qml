// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A Blueprint surface (Card, Popover, Menu, Dialog, Navbar) with its
// elevation shadows. Shadow layers are spec section 1, "Elevation shadows".
// In light themes the 1px ring sits outside the surface, in dark themes inside.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects

Item {
    id: root

    property color color: "white"
    property real radius: 4
    property int elevation: 0
    property bool dark: false
    property bool ring: true
    // Extra opaque 1px border outside the surface (dark popovers use #5e6064).
    property color outerBorder: "transparent"

    readonly property color ringColor: dark ? Qt.rgba(1, 1, 1, 0.2)
                                            : Qt.rgba(0, 0, 0, elevation === 0 ? 0.15 : 0.1)

    // [x, y, blur, spread, color]
    readonly property var lightLayers: [
        [[0, 0, 5, 0, Qt.rgba(0, 0, 0, 0.02)]],
        [[0, 1, 3, 0, Qt.rgba(0, 0, 0, 0.1)], [0, 1, 2, -1, Qt.rgba(0, 0, 0, 0.1)]],
        [[0, 4, 6, -4, Qt.rgba(0, 0, 0, 0.1)], [0, 10, 15, -3, Qt.rgba(0, 0, 0, 0.1)]],
        [[0, 20, 25, -5, Qt.rgba(0, 0, 0, 0.1)], [0, 10, 15, -3, Qt.rgba(0, 0, 0, 0.1)]],
        [[0, 25, 50, -12, Qt.rgba(0, 0, 0, 0.3)]]
    ]
    readonly property var darkLayers: [
        [[0, 0, 10, 0, Qt.rgba(0, 0, 0, 0.2)]],
        [[0, 1, 10, 0, Qt.rgba(0, 0, 0, 0.2)], [0, 1, 10, -1, Qt.rgba(0, 0, 0, 0.2)]],
        [[0, 4, 6, -4, Qt.rgba(0, 0, 0, 0.5)], [0, 10, 30, -5, Qt.rgba(0, 0, 0, 0.5)]],
        [[0, 20, 25, -5, Qt.rgba(0, 0, 0, 0.3)], [0, 10, 30, -5, Qt.rgba(0, 0, 0, 0.3)]],
        [[0, 25, 60, -12, Qt.rgba(0, 0, 0, 0.85)]]
    ]

    Repeater {
        model: root.dark ? root.darkLayers[Math.max(0, Math.min(4, root.elevation))]
                         : root.lightLayers[Math.max(0, Math.min(4, root.elevation))]
        // CSS blur radius b ~ a gaussian with sigma b/2; RectangularShadow's
        // blur is the full extent, so it matches CSS directly.
        RectangularShadow {
            required property var modelData
            x: modelData[0] - modelData[3]
            y: modelData[1] - modelData[3]
            width: root.width + 2 * modelData[3]
            height: root.height + 2 * modelData[3]
            blur: modelData[2]
            radius: Math.max(0, root.radius + modelData[3])
            color: modelData[4]
        }
    }

    Rectangle {
        visible: root.outerBorder.a > 0
        anchors.fill: parent
        anchors.margins: -1
        radius: root.radius + 1
        color: root.outerBorder
    }
    Rectangle {
        visible: !root.dark && root.ring
        anchors.fill: parent
        anchors.margins: -1
        radius: root.radius + 1
        color: root.ringColor
    }
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.color
        border.width: root.dark && root.ring ? 1 : 0
        border.color: root.ringColor
        // The dark themes' hairline top highlight (inset 0 .5px #fff/8%).
        Rectangle {
            visible: root.dark && root.elevation > 0
            x: root.radius; width: parent.width - 2 * root.radius
            y: 1; height: 1
            color: Qt.rgba(1, 1, 1, 0.05)
        }
    }
}
