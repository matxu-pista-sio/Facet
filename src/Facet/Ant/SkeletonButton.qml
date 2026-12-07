// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// A button-shaped Skeleton.Button placeholder: controlHeight tall and twice
// as wide (Ant.size sets small / large).
//
//     SkeletonButton { active: true }
//     SkeletonButton { shape: "round" }           // "default", "round" or "circle"
//     SkeletonButton { block: true }              // fills its width
import QtQuick
import Facet.Ant

DataSkeletonBlock {
    id: root

    property string shape: "default"
    property bool block: false

    readonly property real __height: Ant.size === Ant.Small ? token.controlHeightSM
                                   : Ant.size === Ant.Large ? token.controlHeightLG : token.controlHeight

    token: Ant.token
    implicitWidth: shape === "circle" ? __height : 2 * __height
    implicitHeight: __height
    width: block && parent ? parent.width : implicitWidth
    radius: shape === "circle" || shape === "round" ? __height / 2 : token.borderRadiusSM

    NumberAnimation on phase {
        from: -3
        to: 0
        duration: 1400
        loops: Animation.Infinite
        running: root.active && root.visible
        easing.type: Easing.Bezier
        easing.bezierCurve: [0.25, 0.1, 0.25, 1, 1, 1]
    }
}
