// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The surface of antd popups (popover, dropdown, modal, ...): a rounded fill
// over a layered shadow token (boxShadow, boxShadowSecondary,
// dropShadowPopover, boxShadowDrawer*).
import QtQuick
import Facet.Ant

Item {
    id: root

    property color color
    property real radius
    property var layers: []
    property real topLeftRadius: radius
    property real topRightRadius: radius
    property real bottomLeftRadius: radius
    property real bottomRightRadius: radius

    BoxShadow {
        anchors.fill: parent
        layers: root.layers
        radius: root.radius
    }
    Rectangle {
        anchors.fill: parent
        topLeftRadius: root.topLeftRadius
        topRightRadius: root.topRightRadius
        bottomLeftRadius: root.bottomLeftRadius
        bottomRightRadius: root.bottomRightRadius
        color: root.color
    }
}
