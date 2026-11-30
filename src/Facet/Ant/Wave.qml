// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd's click "wave": a ring that grows 6px outside the control while it
// fades (box-shadow 0 -> 6px over 0.4s, opacity 0.2 -> 0 over 2s, both
// motionEaseOutCirc). Place it as the first child of a background and call
// trigger(color) on click.
import QtQuick

Item {
    id: root

    property real radius: 6
    property color color: "transparent"
    property list<real> easing: [0.08, 0.82, 0.17, 1, 1, 1]
    property real spread: 0

    function trigger(c: color) {
        color = c
        anim.restart()
    }

    anchors.fill: parent
    z: -1

    Rectangle {
        id: ring
        anchors.fill: parent
        anchors.margins: -root.spread
        radius: root.radius + root.spread
        color: root.color
        opacity: 0
        visible: anim.running
    }

    ParallelAnimation {
        id: anim
        NumberAnimation { target: root; property: "spread"; from: 0; to: 6; duration: 400; easing.type: Easing.Bezier; easing.bezierCurve: root.easing }
        NumberAnimation { target: ring; property: "opacity"; from: 0.2; to: 0; duration: 2000; easing.type: Easing.Bezier; easing.bezierCurve: root.easing }
    }
}
