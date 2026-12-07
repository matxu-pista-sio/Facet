// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One antd Pagination item (pagination/style): a page number, the prev /
// next arrows, or a jumper ("•••" that turns into a double arrow on hover).
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.AbstractButton {
    id: control

    // "page", "prev", "next", "jumpPrev" or "jumpNext".
    property string kind: "page"
    property int page: 0
    property bool active: false
    property real size: 32

    readonly property AntToken __t: Ant.token
    readonly property bool __page: kind === "page"
    readonly property bool __jumper: kind === "jumpPrev" || kind === "jumpNext"
    readonly property bool __showArrows: __jumper && (hovered || visualFocus)

    implicitWidth: Math.max(size, __page ? label.implicitWidth + 2 * (__t.marginXXS * 1.5) + 2 * __t.lineWidth : size)
    implicitHeight: size
    focusPolicy: Qt.TabFocus
    hoverEnabled: true

    contentItem: Item {
        Text {
            id: label
            visible: control.__page
            anchors.centerIn: parent
            text: control.page
            font.pixelSize: control.__t.fontSize
            font.weight: control.active ? control.__t.fontWeightStrong : Font.Normal
            color: !control.enabled ? control.__t.colorTextDisabled
                 : control.active ? (control.hovered ? control.__t.colorPrimaryHover : control.__t.colorPrimary)
                 : control.__t.colorText
        }

        Icon {
            visible: control.kind === "prev" || control.kind === "next"
            anchors.centerIn: parent
            name: control.kind === "prev" ? "LeftOutlined" : "RightOutlined"
            size: control.__t.fontSizeSM
            color: control.enabled ? control.__t.colorText : control.__t.colorTextDisabled
        }

        // Jumper: EllipsisOutlined (sizeLG) cross-fading to a double arrow.
        Icon {
            visible: control.__jumper
            anchors.centerIn: parent
            name: "EllipsisOutlined"
            size: control.__t.sizeLG
            color: control.__t.colorTextDisabled
            opacity: control.__showArrows && control.enabled ? 0 : 1
            Behavior on opacity {
                NumberAnimation { duration: control.__t.motionDurationMid }
            }
        }
        Icon {
            visible: control.__jumper
            anchors.centerIn: parent
            name: control.kind === "jumpPrev" ? "DoubleLeftOutlined" : "DoubleRightOutlined"
            size: control.__t.fontSizeSM
            color: control.__t.colorPrimary
            opacity: control.__showArrows && control.enabled ? 1 : 0
            Behavior on opacity {
                NumberAnimation { duration: control.__t.motionDurationMid }
            }
        }
    }

    background: Rectangle {
        radius: control.__t.borderRadius
        color: !control.enabled ? (control.active ? control.__t.controlItemBgActiveDisabled : "transparent")
             : control.active ? control.__t.colorBgContainer
             : control.__jumper ? "transparent"
             : control.down ? control.__t.colorBgTextActive
             : control.hovered ? control.__t.colorBgTextHover : "transparent"
        border.width: control.__t.lineWidth
        border.color: !control.active ? "transparent"
                    : !control.enabled ? control.__t.colorBorder
                    : control.hovered ? control.__t.colorPrimaryHover : control.__t.colorPrimary

        Behavior on color {
            ColorAnimation { duration: control.__t.motionDurationMid }
        }

        // Pagination's lineWidthFocus component token is 1 (not the global 3).
        FocusOutline {
            visible: control.visualFocus
            targetRadius: control.__t.borderRadius
            lineWidth: control.__t.lineWidth
            border.color: control.__t.colorPrimaryBorder
        }
    }
}
