// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The row of CheckDelegate, RadioDelegate and SwitchDelegate, drawn like an
// antd dropdown menu item (dropdown/style/index.js): borderRadiusSM,
// controlItemBgHover on hover, controlItemBgActive (and ...ActiveHover)
// when highlighted.
import QtQuick
import Facet.Ant

Rectangle {
    id: root

    required property AntToken token
    property bool hovered
    property bool highlighted
    property bool focusVisible

    implicitHeight: token.controlHeight
    radius: token.borderRadiusSM
    color: !enabled ? "transparent"
         : highlighted ? (hovered ? token.controlItemBgActiveHover : token.controlItemBgActive)
         : hovered ? token.controlItemBgHover : "transparent"

    Behavior on color { ColorAnimation { duration: root.token.motionDurationMid } }

    FocusOutline {
        visible: root.focusVisible
        targetRadius: root.radius
        lineWidth: root.token.lineWidthFocus
        border.color: root.token.colorPrimaryBorder
    }
}
