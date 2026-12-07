// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Popover: a titled popup anchored to the item it is declared in, with
// the rounded arrow pointing at it. It opens on hover (after 100ms) or on
// click, like antd's `trigger`, or under your control with "manual".
//
//     Button {
//         text: "Hover me"
//         Popover {
//             title: "Title"
//             Label { text: "Content" }
//             Label { text: "Content" }
//         }
//     }
//     Button {
//         text: "Click me"
//         Popover { trigger: "click"; placement: "bottomLeft"; Label { text: "Content" } }
//     }
//
// placement: top (default), topLeft, topRight, bottom, bottomLeft,
// bottomRight, left, leftTop, leftBottom, right, rightTop, rightBottom.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Popup {
    id: control

    property string title
    // Where the popover sits relative to the item it is declared in.
    property string placement: "top"
    // Show the arrow (antd `arrow`).
    property bool arrow: true
    // "hover", "click" or "manual" (open() / close() / visible yourself).
    property string trigger: "hover"
    property int mouseEnterDelay: 100
    property int mouseLeaveDelay: 100
    // The content, stacked vertically under the title.
    default property alias content: body.data

    // Popconfirm draws the title itself.
    property bool __showTitle: true

    readonly property AntToken __t: Ant.token
    readonly property string __side: placement.startsWith("top") ? "top"
                                   : placement.startsWith("bottom") ? "bottom"
                                   : placement.startsWith("left") ? "left" : "right"
    readonly property bool __vertical: __side === "top" || __side === "bottom"
    readonly property real __gap: (arrow ? __t.sizePopupArrow / 2 : 0) + __t.marginXXS
    readonly property real __targetWidth: parent ? parent.width : 0
    readonly property real __targetHeight: parent ? parent.height : 0
    // Arrow offsets from getArrowOffsetToken() (contentRadius borderRadiusLG).
    readonly property real __arrowOffsetHorizontal: __t.borderRadiusLG > 12 ? __t.borderRadiusLG + 2 : 12
    readonly property real __arrowOffsetVertical: 8

    x: {
        if (__side === "left")
            return -width - __gap
        if (__side === "right")
            return __targetWidth + __gap
        if (placement.endsWith("Left"))
            return 0
        if (placement.endsWith("Right"))
            return __targetWidth - width
        return Math.round((__targetWidth - width) / 2)
    }
    y: {
        if (__side === "top")
            return -height - __gap
        if (__side === "bottom")
            return __targetHeight + __gap
        if (placement.endsWith("Top"))
            return 0
        if (placement.endsWith("Bottom"))
            return __targetHeight - height
        return Math.round((__targetHeight - height) / 2)
    }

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
    margins: 8
    font.pixelSize: __t.fontSize
    // Presses on the item itself toggle the popover instead of closing it.
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent
    transformOrigin: __side === "top" ? T.Popup.Bottom : __side === "bottom" ? T.Popup.Top
                   : __side === "left" ? T.Popup.Right : T.Popup.Left

    enter: Transition {
        NumberAnimation { property: "scale"; from: 0.8; to: 1; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutCirc }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutCirc }
    }
    exit: Transition {
        NumberAnimation { property: "scale"; from: 1; to: 0.8; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOutCirc }
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOutCirc }
    }

    contentItem: Column {
        spacing: control.__t.marginXS

        Text {
            visible: control.__showTitle && control.title.length > 0
            // antd titleMinWidth
            width: Math.max(177, implicitWidth)
            text: control.title
            color: control.__t.colorTextHeading
            font.pixelSize: control.__t.fontSize
            font.weight: control.__t.fontWeightStrong
        }
        Column {
            id: body
        }
    }

    background: Item {
        OverlaySurface {
            anchors.fill: parent
            color: control.__t.colorBgElevated
            radius: control.__t.borderRadiusLG
            layers: control.__t.dropShadowPopover
        }
        OverlayArrow {
            visible: control.arrow
            edge: control.__side === "top" ? Qt.BottomEdge : control.__side === "bottom" ? Qt.TopEdge
                : control.__side === "left" ? Qt.RightEdge : Qt.LeftEdge
            color: control.__t.colorBgElevated
            arrowSize: control.__t.sizePopupArrow
            outerRadius: control.__t.borderRadiusOuter
            tipRadius: control.__t.borderRadiusXS
            shadow: control.__t.dropShadowPopover[1]
            x: {
                if (control.__side === "left")
                    return parent.width
                if (control.__side === "right")
                    return -width
                if (control.placement.endsWith("Left"))
                    return control.__arrowOffsetHorizontal
                if (control.placement.endsWith("Right"))
                    return parent.width - width - control.__arrowOffsetHorizontal
                return Math.round((parent.width - width) / 2)
            }
            y: {
                if (control.__side === "top")
                    return parent.height
                if (control.__side === "bottom")
                    return -height
                if (control.placement.endsWith("Top"))
                    return control.__arrowOffsetVertical
                if (control.placement.endsWith("Bottom"))
                    return parent.height - height - control.__arrowOffsetVertical
                return Math.round((parent.height - height) / 2)
            }
        }
        // Keeps a hover popover open while the pointer is over it.
        HoverHandler {
            id: popupHover
        }
    }

    T.Overlay.modal: Rectangle {
        color: control.__t.colorBgMask
    }
    T.Overlay.modeless: Rectangle {
        color: "transparent"
    }

    // Triggers. The handlers are created as children of the item the popover
    // is declared in: a handler that belongs to the popup itself cannot be
    // moved onto another item.
    property HoverHandler __targetHover: null
    property TapHandler __targetTap: null

    readonly property Component __hoverComponent: Component {
        HoverHandler { }
    }
    // Buttons open the popover from their own clicked() signal; any other
    // item gets a passive TapHandler.
    readonly property T.AbstractButton __targetButton: parent as T.AbstractButton
    readonly property Connections __clickConnection: Connections {
        target: control.__targetButton
        enabled: control.trigger === "click"
        function onClicked() {
            if (control.visible)
                control.close()
            else
                control.open()
        }
    }
    readonly property Component __tapComponent: Component {
        TapHandler {
            enabled: control.trigger === "click" && control.__targetButton === null
            onTapped: control.visible ? control.close() : control.open()
        }
    }

    function __detachTriggers() {
        if (__targetHover)
            __targetHover.destroy()
        if (__targetTap)
            __targetTap.destroy()
        __targetHover = null
        __targetTap = null
    }
    function __attachTriggers() {
        __detachTriggers()
        if (!parent)
            return
        __targetHover = __hoverComponent.createObject(parent) as HoverHandler
        __targetTap = __tapComponent.createObject(parent) as TapHandler
    }

    onParentChanged: __attachTriggers()
    Component.onCompleted: __attachTriggers()
    Component.onDestruction: __detachTriggers()

    readonly property Timer __hoverTimer: Timer {
        readonly property bool wanted: control.trigger === "hover"
                                        && ((control.__targetHover !== null && control.__targetHover.hovered)
                                            || popupHover.hovered)
        interval: wanted ? control.mouseEnterDelay : control.mouseLeaveDelay
        onWantedChanged: restart()
        onTriggered: {
            if (wanted)
                control.open()
            else
                control.close()
        }
    }
}
