// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The add button of antd's editable-card tabs (tabs/style, nav-add): a
// square as tall as the card tabs with their 1px colorBorderSecondary
// border and borderRadiusLG top corners, no fill, and a PlusOutlined icon
// in colorText that turns itemHoverColor (colorPrimaryHover) on hover and
// itemActiveColor (colorPrimaryActive) while pressed; the keyboard focus
// ring sits inside it.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.AbstractButton {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property color __color: !enabled ? __t.colorTextDisabled
        : down ? __t.colorPrimaryActive
        : hovered ? __t.colorPrimaryHover : __t.colorText

    implicitWidth: implicitHeight
    implicitHeight: __t.controlHeightLG
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.TabFocus

    Accessible.name: qsTr("Add tab")

    contentItem: Item {
        Icon {
            anchors.centerIn: parent
            name: "PlusOutlined"
            size: control.__t.fontSize
            color: control.__color
            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationSlow }
            }
        }
    }

    background: Rectangle {
        topLeftRadius: control.__t.borderRadiusLG
        topRightRadius: control.__t.borderRadiusLG
        color: "transparent"
        border.width: control.__t.lineWidth
        border.color: control.__t.colorBorderSecondary

        // genFocusOutline(token, -3): inside the button.
        FocusOutline {
            visible: control.visualFocus
            offset: -3
            targetRadius: 0
            lineWidth: control.__t.lineWidthFocus
            border.color: control.__t.colorPrimaryBorder
        }
    }
}
