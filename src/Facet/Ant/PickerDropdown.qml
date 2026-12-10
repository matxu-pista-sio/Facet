// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The popup of antd's pickers (date-picker/style/index.js): the
// panel-container surface (colorBgElevated, borderRadiusLG,
// boxShadowSecondary) with the slide-up motion (scaleY 0.8 -> 1 and opacity
// over motionDurationMid; motionEaseOutQuint in, motionEaseInQuint out).
// Range pickers add the rounded arrow pointing at the active input
// (`arrowX`), with sizePopupArrow * 2/3 of room for it. The picker sets x,
// y and contentItem; `above` flips the motion and the arrow when it opens
// upwards.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Popup {
    id: control

    property bool above
    // x of the arrow's left edge; negative hides the arrow.
    property real arrowX: -1
    property real yScale: 1

    readonly property AntToken __t: Ant.token
    readonly property real __arrowSpace: arrowX >= 0 ? __t.sizePopupArrow * 2 / 3 : 0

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
    // The panel's own Button and Link are default-sized, like antd's.
    Ant.size: Ant.Middle
    Ant.wave: parent ? parent.Ant.wave : true

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 0
    topPadding: above ? 0 : __arrowSpace
    bottomPadding: above ? __arrowSpace : 0
    margins: __t.paddingXS
    font.pixelSize: __t.fontSize
    // Presses on the picker itself are handled by the picker.
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent

    // Scale the content with the surface, from the edge next to the picker.
    readonly property Scale contentScale: Scale {
        origin.y: control.above ? control.contentItem ? control.contentItem.height + control.bottomPadding : 0
                                : -control.topPadding
        yScale: control.yScale
    }
    onContentItemChanged: {
        if (contentItem)
            contentItem.transform = [contentScale]
    }

    background: Item {
        transform: Scale {
            origin.y: control.above ? control.height : 0
            yScale: control.yScale
        }

        OverlaySurface {
            y: control.above ? 0 : control.__arrowSpace
            width: parent.width
            height: parent.height - control.__arrowSpace
            color: control.__t.colorBgElevated
            radius: control.__t.borderRadiusLG
            layers: control.__t.boxShadowSecondary
        }
        OverlayArrow {
            visible: control.arrowX >= 0
            edge: control.above ? Qt.BottomEdge : Qt.TopEdge
            x: control.arrowX
            y: control.above ? parent.height - control.__arrowSpace : control.__arrowSpace - height
            color: control.__t.colorBgElevated
            arrowSize: control.__t.sizePopupArrow
            outerRadius: control.__t.borderRadiusOuter
            tipRadius: control.__t.borderRadiusXS
            shadow: control.__t.boxShadowPopoverArrow.length > 0 ? control.__t.boxShadowPopoverArrow[0] : null

            Behavior on x {
                NumberAnimation { duration: control.__t.motionDurationSlow; easing.type: Easing.OutQuad }
            }
        }
    }

    enter: Transition {
        NumberAnimation { property: "yScale"; from: 0.8; to: 1; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutQuint }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutQuint }
    }
    exit: Transition {
        NumberAnimation { property: "yScale"; from: 1; to: 0.8; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInQuint }
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInQuint }
    }
}
