// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Popup drawn as an antd Popover surface: colorBgElevated, borderRadiusLG,
// 12px padding, the popover drop shadow and antd's "zoom-big" motion
// (scale 0.8 -> 1 with a fade, motionDurationMid). Modal popups dim the
// window with colorBgMask. For a titled popover anchored to an item, with
// an arrow, use the Popover component.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Popup {
    id: control

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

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

    padding: 12
    font.pixelSize: __t.fontSize

    enter: Transition {
        NumberAnimation { property: "scale"; from: 0.8; to: 1; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutCirc }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutCirc }
    }
    exit: Transition {
        NumberAnimation { property: "scale"; from: 1; to: 0.8; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOutCirc }
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOutCirc }
    }

    background: OverlaySurface {
        color: control.__t.colorBgElevated
        radius: control.__t.borderRadiusLG
        layers: control.__t.dropShadowPopover
    }

    T.Overlay.modal: Rectangle {
        color: control.__t.colorBgMask
    }
    T.Overlay.modeless: Rectangle {
        color: "transparent"
    }
}
