// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Menu drawn as an antd Dropdown menu: colorBgElevated, borderRadiusLG,
// paddingXXS around the items, boxShadowSecondary, and antd's "slide-up"
// motion (the menu unfolds downwards from scaleY 0.8 while it fades in,
// motionDurationMid, motionEaseOutQuint). Submenus open 4px to the side.
//
//     Menu {
//         Action { text: "Copy"; icon.name: "CopyOutlined"; shortcut: "Ctrl+C" }
//         MenuSeparator { }
//         MenuItem { text: "Delete"; icon.name: "DeleteOutlined"; Ant.danger: true }
//     }
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Menu {
    id: control

    readonly property AntToken __t: Ant.token
    // Vertical scale animated by the enter / exit transitions.
    property real __slide: 1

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

    margins: 0
    padding: __t.paddingXXS
    overlap: -__t.marginXXS
    font.pixelSize: __t.fontSize

    delegate: MenuItem { }

    contentItem: ListView {
        // As wide as the widest item, like a dropdown sized to its content.
        implicitWidth: {
            let w = 0
            for (let i = 0; i < control.count; ++i) {
                const item = control.itemAt(i)
                if (item)
                    w = Math.max(w, item.implicitWidth)
            }
            return w
        }
        implicitHeight: contentHeight
        model: control.contentModel
        interactive: Window.window
                     ? contentHeight + control.topPadding + control.bottomPadding > control.height
                     : false
        clip: interactive
        currentIndex: control.currentIndex
        transform: Scale { origin.y: -control.topPadding; yScale: control.__slide }
    }

    enter: Transition {
        NumberAnimation { property: "__slide"; from: 0.8; to: 1; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutQuint }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutQuint }
    }
    exit: Transition {
        NumberAnimation { property: "__slide"; from: 1; to: 0.8; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInQuint }
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInQuint }
    }

    background: OverlaySurface {
        implicitWidth: 96
        implicitHeight: control.__t.controlHeight + 2 * control.__t.paddingXXS
        color: control.__t.colorBgElevated
        radius: control.__t.borderRadiusLG
        layers: control.__t.boxShadowSecondary
        transform: Scale { yScale: control.__slide }
    }

    T.Overlay.modal: Rectangle {
        color: "transparent"
    }
    T.Overlay.modeless: Rectangle {
        color: "transparent"
    }
}
