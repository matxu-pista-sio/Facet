// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd's submenu arrow (menu/style genSubMenuArrowStyle): two 6 x 1.5 bars
// (menuArrowSize 10 x 0.6 / 0.15) drawn in the text color. "right" is the
// popup arrow (>), "down" and "up" the inline arrow when closed and open;
// it turns over motionDurationSlow.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    property string direction: "down"
    property color color: "black"
    property real size: 10
    property int duration: 300
    property list<real> easing: [0.645, 0.045, 0.355, 1, 1, 1]

    readonly property real __offset: size * 0.25
    readonly property real __d: __offset * Math.SQRT1_2
    // Each bar is placed as translate-then-rotate, like the CSS transforms.
    readonly property var __bars: direction === "right"
        ? [{ dx: __d, dy: -__d, angle: 45 }, { dx: __d, dy: __d, angle: -45 }]
        : direction === "up"
        ? [{ dx: __d, dy: __d, angle: 45 }, { dx: -__d, dy: __d, angle: -45 }]
        : [{ dx: __d, dy: -__d, angle: -45 }, { dx: -__d, dy: -__d, angle: 45 }]
    readonly property real __lift: direction === "up" ? -size * 0.2 : 0

    implicitWidth: size
    implicitHeight: size

    Repeater {
        model: 2
        delegate: Rectangle {
            id: bar
            required property int index
            readonly property var spec: root.__bars[index]
            width: root.size * 0.6
            height: root.size * 0.15
            radius: height / 2
            color: root.color
            x: root.width / 2 - width / 2 + spec.dx
            y: root.height / 2 - height / 2 + spec.dy + root.__lift
            rotation: spec.angle
            antialiasing: true

            Behavior on x { NumberAnimation { duration: root.duration; easing.type: Easing.Bezier; easing.bezierCurve: root.easing } }
            Behavior on y { NumberAnimation { duration: root.duration; easing.type: Easing.Bezier; easing.bezierCurve: root.easing } }
            Behavior on rotation { NumberAnimation { duration: root.duration; easing.type: Easing.Bezier; easing.bezierCurve: root.easing } }
            Behavior on color { ColorAnimation { duration: root.duration } }
        }
    }
}
