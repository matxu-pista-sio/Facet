// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd's Spin indicator (spin/style/index.js): four dots of
// (size - marginXXS / 2) / 2 in the corners of a `size` box, scaled to 0.75,
// pulsing between 0.3 and 1 opacity (1s, alternating, staggered by 0.4s)
// while the box turns from 45 to 405 degrees every 1.2s. When stopped it
// shrinks to 0.3 and fades out over motionDurationSlow.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property real size: token.controlHeightLG / 2
    property color color: token.colorPrimary
    property bool running: true

    readonly property real dotSize: (size - token.marginXXS / 2) / 2
    readonly property bool animating: running && visible

    implicitWidth: size
    implicitHeight: size

    Item {
        id: holder
        anchors.fill: parent
        rotation: 45
        opacity: root.running ? 1 : 0
        scale: root.running ? 1 : 0.3

        Behavior on opacity { NumberAnimation { duration: root.token.motionDurationSlow } }
        Behavior on scale { NumberAnimation { duration: root.token.motionDurationSlow } }

        RotationAnimator on rotation {
            from: 45
            to: 405
            duration: 1200
            loops: Animation.Infinite
            running: root.animating
        }

        Repeater {
            model: 4
            Rectangle {
                id: dot
                required property int index
                // Top-left, top-right, bottom-right, bottom-left.
                x: index === 1 || index === 2 ? root.size - width : 0
                y: index >= 2 ? root.size - height : 0
                width: root.dotSize
                height: root.dotSize
                radius: width / 2
                scale: 0.75
                color: root.color
                opacity: 0.3

                SequentialAnimation on opacity {
                    running: root.animating
                    PauseAnimation { duration: dot.index * 400 }
                    SequentialAnimation {
                        loops: Animation.Infinite
                        NumberAnimation { from: 0.3; to: 1; duration: 1000 }
                        NumberAnimation { from: 1; to: 0.3; duration: 1000 }
                    }
                }
            }
        }
    }
}
