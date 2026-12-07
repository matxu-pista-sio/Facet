// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Tooltip: colorBgSpotlight with white text, borderRadius, 6px 8px
// padding, at least controlHeight tall and at most 250px wide (longer text
// wraps), the rounded arrow pointing at the parent's center, and the fast
// zoom (motionDurationFast). It opens above its parent, 12px away
// (half the arrow + marginXXS), like antd's placement "top".
//
//     Button { text: "Hover me"; ToolTip.visible: hovered; ToolTip.text: "prompt text" }
//     ToolTip { visible: true; text: "Custom color"; color: "#108ee9" }
//
// `color` is a Facet.Ant addition (antd's `color` prop).
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.ToolTip {
    id: control

    // Background color (antd `color`); the arrow follows it.
    property color color: __t.colorBgSpotlight

    readonly property AntToken __t: Ant.token
    readonly property real __gap: __t.sizePopupArrow / 2 + __t.marginXXS
    readonly property bool __above: y < 0

    x: parent ? Math.round((parent.width - width) / 2) : 0
    y: -implicitHeight - __gap

    implicitWidth: Math.min(250, Math.max(__t.borderRadius * 2 + __t.sizePopupArrow,
                                          implicitContentWidth + leftPadding + rightPadding))
    implicitHeight: Math.max(__t.controlHeight, implicitContentHeight + topPadding + bottomPadding)

    // Popups attach to their window's Ant object, so a seed set on an item
    // (theme, primary color, ...) would not reach them. Follow the item the
    // popup belongs to instead; a binding on the popup itself still wins.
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

    margins: 8
    topPadding: __t.paddingSM / 2
    bottomPadding: __t.paddingSM / 2
    leftPadding: __t.paddingXS
    rightPadding: __t.paddingXS
    font.pixelSize: __t.fontSize
    delay: 100
    transformOrigin: __above ? T.Popup.Bottom : T.Popup.Top
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent | T.Popup.CloseOnReleaseOutsideParent

    enter: Transition {
        NumberAnimation { property: "scale"; from: 0.8; to: 1; duration: control.__t.motionDurationFast; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutCirc }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: control.__t.motionDurationFast; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutCirc }
    }
    exit: Transition {
        NumberAnimation { property: "scale"; from: 1; to: 0.8; duration: control.__t.motionDurationFast; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOutCirc }
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: control.__t.motionDurationFast; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOutCirc }
    }

    contentItem: Text {
        text: control.text
        font: control.font
        wrapMode: Text.Wrap
        verticalAlignment: Text.AlignVCenter
        lineHeightMode: Text.FixedHeight
        lineHeight: control.__t.fontHeight
        color: control.__t.colorTextLightSolid
    }

    background: Item {
        OverlaySurface {
            anchors.fill: parent
            color: control.color
            radius: control.__t.borderRadius
            layers: control.__t.dropShadowPopover
        }
        OverlayArrow {
            // Point at the parent's center, but stay clear of the corners.
            readonly property real targetCenter: control.parent ? control.parent.width / 2 - control.x : parent.width / 2
            x: Math.max(control.__t.borderRadius,
                        Math.min(parent.width - width - control.__t.borderRadius, targetCenter - width / 2))
            y: control.__above ? parent.height : -height
            edge: control.__above ? Qt.BottomEdge : Qt.TopEdge
            color: control.color
            arrowSize: control.__t.sizePopupArrow
            outerRadius: Math.min(control.__t.borderRadiusOuter, 4)
            tipRadius: control.__t.borderRadiusXS
            shadow: control.__t.dropShadowPopover[1]
        }
    }
}
