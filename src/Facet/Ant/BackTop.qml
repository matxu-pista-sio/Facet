// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design FloatButton.BackTop: a FloatButton that appears once `target`
// is scrolled down by visibilityHeight and scrolls it back to the top.
//
//     Flickable { id: page; ... }
//     BackTop {
//         target: page
//         anchors.right: parent.right; anchors.bottom: parent.bottom
//         anchors.rightMargin: 24; anchors.bottomMargin: 48
//     }
import QtQuick
import Facet.Ant

FloatButton {
    id: control

    property Flickable target
    property real visibilityHeight: 400
    // Scroll duration in ms (antd: 450).
    property int duration: 450

    readonly property bool __shown: target !== null && target.contentY - target.originY >= visibilityHeight

    icon.name: "VerticalAlignTopOutlined"
    opacity: __shown ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        NumberAnimation { duration: control.__t.motionDurationMid }
    }

    onClicked: {
        if (target) {
            scroll.to = target.originY
            scroll.restart()
        }
    }

    NumberAnimation {
        id: scroll
        target: control.target
        property: "contentY"
        duration: control.duration
        easing.type: Easing.InOutCubic
    }
}
