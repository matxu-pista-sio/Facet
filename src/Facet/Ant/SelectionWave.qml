// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd's click wave with configurable timing. Checkbox and Radio use the
// "quick" wave (box-shadow 0 -> 6px and opacity 0.2 -> 0, both over
// motionDurationSlow with motionEaseInOut); other controls use the normal
// one (0.4s / 2s with motionEaseOutCirc, see Wave.qml). Place it as a child
// of the element that waves and call trigger(color).
import QtQuick

Item {
    id: root

    property real radius: 0
    property int spreadDuration: 300
    property int fadeDuration: 300
    property list<real> easing: [0.645, 0.045, 0.355, 1, 1, 1]
    property real spread: 0

    function trigger(c: color) {
        ring.color = c
        anim.restart()
    }

    anchors.fill: parent
    z: -1

    Rectangle {
        id: ring
        anchors.fill: parent
        anchors.margins: -root.spread
        radius: root.radius + root.spread
        opacity: 0
        visible: anim.running
    }

    ParallelAnimation {
        id: anim
        NumberAnimation { target: root; property: "spread"; from: 0; to: 6; duration: root.spreadDuration; easing.type: Easing.Bezier; easing.bezierCurve: root.easing }
        NumberAnimation { target: ring; property: "opacity"; from: 0.2; to: 0; duration: root.fadeDuration; easing.type: Easing.Bezier; easing.bezierCurve: root.easing }
    }
}
