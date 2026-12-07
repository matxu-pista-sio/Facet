// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The close "X" of antd Modal (32px) and Drawer (24px): colorIcon, hover
// colorIconHover on colorBgTextHover, pressed colorBgTextActive.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Button {
    id: control

    property real boxSize: Ant.token.controlHeight
    readonly property AntToken __t: Ant.token

    implicitWidth: boxSize
    implicitHeight: boxSize
    padding: 0
    focusPolicy: Qt.TabFocus
    Accessible.name: qsTr("Close")

    contentItem: Item {
        Icon {
            anchors.centerIn: parent
            name: "CloseOutlined"
            size: control.__t.fontSizeLG
            color: control.hovered ? control.__t.colorIconHover : control.__t.colorIcon
        }
    }

    background: Rectangle {
        radius: control.__t.borderRadiusSM
        color: control.down ? control.__t.colorBgTextActive
             : control.hovered ? control.__t.colorBgTextHover : "transparent"
        Behavior on color {
            ColorAnimation { duration: control.__t.motionDurationMid }
        }
        FocusOutline {
            visible: control.visualFocus
            targetRadius: control.__t.borderRadiusSM
            lineWidth: control.__t.lineWidthFocus
            border.color: control.__t.colorPrimaryBorder
        }
    }
}
