// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// An avatar-shaped Skeleton.Avatar placeholder (Ant.size sets small /
// large; size overrides it in pixels).
//
//     SkeletonAvatar { active: true }
//     SkeletonAvatar { shape: "square"; size: 48 }
import QtQuick
import Facet.Ant

DataSkeletonBlock {
    id: root

    // "circle" or "square".
    property string shape: "circle"
    property real size: Ant.size === Ant.Small ? token.controlHeightSM
                      : Ant.size === Ant.Large ? token.controlHeightLG : token.controlHeight

    token: Ant.token
    implicitWidth: size
    implicitHeight: size
    radius: shape === "circle" ? size / 2 : token.borderRadiusSM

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
