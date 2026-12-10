// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The antd Select / AutoComplete dropdown surface (select/style/dropdown.js):
// colorBgElevated, borderRadiusLG, boxShadowSecondary, paddingXXS, and the
// slide-up motion (scaleY 0.8 -> 1 with opacity over motionDurationMid,
// motionEaseOutQuint in, motionEaseInQuint out) from style/motion/slide.js.
// The control sets y, width and contentItem.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Popup {
    id: root

    required property AntToken token
    property real yScale: 1

    // Popups attach to their window's Ant object, so a seed set on an item
    // (theme, primary color, ...) would not reach what the dropdown holds
    // (scrollbar, icons). Follow the control it belongs to instead.
    Ant.theme: parent ? parent.Ant.theme : Ant.System
    Ant.compact: parent ? parent.Ant.compact : false
    Ant.primaryColor: parent ? parent.Ant.primaryColor : Colors.blue[5]
    Ant.borderRadius: parent ? parent.Ant.borderRadius : 6
    Ant.infoColor: parent ? parent.Ant.infoColor : "#1677ff"
    Ant.successColor: parent ? parent.Ant.successColor : "#52c41a"
    Ant.warningColor: parent ? parent.Ant.warningColor : "#faad14"
    Ant.errorColor: parent ? parent.Ant.errorColor : "#ff4d4f"
    Ant.fontSize: parent ? parent.Ant.fontSize : 14
    Ant.controlHeight: parent ? parent.Ant.controlHeight : 32
    Ant.size: parent ? parent.Ant.size : Ant.Middle
    Ant.wave: parent ? parent.Ant.wave : true

    padding: token.paddingXXS
    font.pixelSize: token.fontSize
    topMargin: token.paddingXS
    bottomMargin: token.paddingXS

    // Scale the content with the surface, both from the popup's top edge.
    readonly property Scale contentScale: Scale {
        origin.y: -root.topPadding
        yScale: root.yScale
    }
    onContentItemChanged: {
        if (contentItem)
            contentItem.transform = [contentScale]
    }

    background: Item {
        transform: Scale { yScale: root.yScale }

        BoxShadow {
            anchors.fill: parent
            layers: root.token.boxShadowSecondary
            radius: root.token.borderRadiusLG
        }
        Rectangle {
            anchors.fill: parent
            radius: root.token.borderRadiusLG
            color: root.token.colorBgElevated
        }
    }

    enter: Transition {
        NumberAnimation { property: "yScale"; from: 0.8; to: 1; duration: root.token.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.token.motionEaseOutQuint }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: root.token.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.token.motionEaseOutQuint }
    }
    exit: Transition {
        NumberAnimation { property: "yScale"; from: 1; to: 0.8; duration: root.token.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.token.motionEaseInQuint }
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: root.token.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.token.motionEaseInQuint }
    }
}
